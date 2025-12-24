package com.com.elear.elearn_platform.service.ai;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Mono;

import java.util.List;
import java.util.Map;

@Service
public class LlmClient {

    private final WebClient webClient;
    private final String model;

    public LlmClient(
            @Value("${ai.openai.api-key}") String apiKey,
            @Value("${ai.openai.model}") String model
    ) {
        this.model = model;
        this.webClient = WebClient.builder()
                .baseUrl("https://api.openai.com/v1/chat/completions")
                .defaultHeader(HttpHeaders.AUTHORIZATION, "Bearer " + apiKey)
                .defaultHeader(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_JSON_VALUE)
                .build();
    }

    public String ask(String question, String context) {
        // Prompt système + contexte + question utilisateur
        String systemPrompt =
                "Tu es un assistant pédagogique pour une plateforme de e-learning. " +
                        "Tu dois répondre en français, simplement, en t'appuyant UNIQUEMENT " +
                        "sur le contexte fourni. Si le contexte ne suffit pas, dis-le honnêtement.";

        Map<String, Object> body = Map.of(
                "model", model,
                "messages", List.of(
                        Map.of("role", "system", "content", systemPrompt),
                        Map.of("role", "user",
                                "content",
                                "Contexte:\n" + context + "\n\nQuestion de l'étudiant:\n" + question)
                )
        );

        Map<String, Object> response = webClient.post()
                .bodyValue(body)
                .retrieve()
                .bodyToMono(Map.class)
                .onErrorResume(ex -> {
                    // En cas d’erreur réseau ou autre, on renvoie un message simple
                    return Mono.just(Map.of(
                            "error", ex.getMessage()
                    ));
                })
                .block();

        if (response == null) {
            return "Je n'ai pas réussi à contacter le modèle IA.";
        }

        if (response.containsKey("error")) {
            return "Erreur IA : " + response.get("error");
        }

        try {
            List<Map<String, Object>> choices =
                    (List<Map<String, Object>>) response.get("choices");
            if (choices == null || choices.isEmpty()) {
                return "Je n'ai pas de réponse disponible pour le moment.";
            }
            Map<String, Object> msg =
                    (Map<String, Object>) choices.get(0).get("message");
            return (String) msg.get("content");
        } catch (Exception e) {
            return "Erreur lors du traitement de la réponse IA.";
        }
    }
}
