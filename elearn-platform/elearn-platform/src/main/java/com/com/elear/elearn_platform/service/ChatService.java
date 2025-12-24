package com.com.elear.elearn_platform.service;

import com.com.elear.elearn_platform.dto.ChatRequest;
import com.com.elear.elearn_platform.dto.ChatResponse;
import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.model.TranscriptSegment;
import com.com.elear.elearn_platform.repository.CourseRepository;
import com.com.elear.elearn_platform.repository.TranscriptSegmentRepository;
import com.com.elear.elearn_platform.service.ai.LlmClient;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class ChatService {

    private final CourseRepository courseRepository;
    private final TranscriptSegmentRepository transcriptSegmentRepository;
    private final RecommendationService recommendationService;
    private final LlmClient llmClient;

    public ChatService(CourseRepository courseRepository,
                       TranscriptSegmentRepository transcriptSegmentRepository,
                       RecommendationService recommendationService,
                       LlmClient llmClient) {
        this.courseRepository = courseRepository;
        this.transcriptSegmentRepository = transcriptSegmentRepository;
        this.recommendationService = recommendationService;
        this.llmClient = llmClient;
    }

    public ChatResponse chat(ChatRequest request) {
        String lowerMsg = request.getMessage().toLowerCase();

        // 1) recherche de cours
        if (containsAny(lowerMsg, Arrays.asList("cours", "course",
                "apprendre", "learn", "recommande", "recommandes"))) {

            List<Course> suggested = suggestCoursesFromMessage(lowerMsg, request.getUserId());
            String answerIa = llmClient.ask(
                    request.getMessage(),
                    "Tu dois proposer quelques cours adaptés à la demande de l'étudiant."
            );
            return new ChatResponse(answerIa, suggested);
        }

        // 2) question sur un cours précis
        if (request.getCourseId() != null) {
            Optional<Course> courseOpt = courseRepository.findById(request.getCourseId());
            if (courseOpt.isPresent()) {
                Course course = courseOpt.get();
                List<TranscriptSegment> relevant =
                        findRelevantSegments(course.getId(), lowerMsg);
                String context = buildContext(relevant);

                String answerIa = llmClient.ask(request.getMessage(), context);
                return new ChatResponse(answerIa, Collections.singletonList(course));
            }
        }

        // 3) NOUVEAU : cas général, sans courseId → on appelle aussi le LLM
        String globalContext =
                "Tu réponds à des questions générales sur l'apprentissage, la programmation, " +
                        "et les cours de la plateforme, même si aucun cours précis n'est fourni.";
        String genericAnswer = llmClient.ask(request.getMessage(), globalContext);
        return new ChatResponse(genericAnswer, Collections.emptyList());
    }

    // ----------- RAG : sélection des segments et contexte -----------

    private List<TranscriptSegment> findRelevantSegments(Long courseId, String lowerMsg) {
        // Récupérer les segments du cours
        List<TranscriptSegment> segments = transcriptSegmentRepository.findAll().stream()
                .filter(s -> s.getVideo() != null
                        && s.getVideo().getCourse() != null
                        && s.getVideo().getCourse().getId().equals(courseId))
                .toList();

        // Découper la question en mots-clés
        String[] words = lowerMsg.split("\\s+");
        Set<String> keywords = Arrays.stream(words)
                .map(String::toLowerCase)
                .filter(w -> w.length() > 2)
                .collect(Collectors.toSet());

        // Score des segments selon le nombre de mots-clés présents
        return segments.stream()
                .filter(s -> s.getText() != null)
                .map(s -> {
                    String textLower = s.getText().toLowerCase();
                    long score = keywords.stream()
                            .filter(textLower::contains)
                            .count();
                    return new AbstractMap.SimpleEntry<>(s, score);
                })
                .filter(e -> e.getValue() > 0)
                .sorted((e1, e2) -> Long.compare(e2.getValue(), e1.getValue()))
                .limit(5)
                .map(AbstractMap.SimpleEntry::getKey)
                .collect(Collectors.toList());
    }

    private String buildContext(List<TranscriptSegment> segments) {
        if (segments.isEmpty()) {
            return "Aucun passage de transcription trouvé pour cette question.";
        }
        return segments.stream()
                .map(s -> {
                    String time = String.format("[t=%.1fs] ", s.getStartTime());
                    return time + s.getText();
                })
                .collect(Collectors.joining("\n---\n"));
    }


    // ----------------- Recommandations de cours -----------------

    private boolean containsAny(String text, List<String> keywords) {
        return keywords.stream().anyMatch(text::contains);
    }

    private List<Course> suggestCoursesFromMessage(String message, Long userId) {

        List<Course> all = courseRepository.findAll();

        if (userId != null) {
            List<Course> recos = recommendationService.getRecommendationsForUser(userId, 5);
            if (!recos.isEmpty()) {
                return recos;
            }
        }

        String[] words = message.split("\\s+");
        Set<String> keywords = Arrays.stream(words)
                .map(String::toLowerCase)
                .collect(Collectors.toSet());

        return all.stream()
                .filter(c -> matchesKeywords(c, keywords))
                .limit(5)
                .collect(Collectors.toList());
    }

    private boolean matchesKeywords(Course c, Set<String> keywords) {
        String haystack = (c.getTitle() + " " + c.getDescription() + " " + c.getTags())
                .toLowerCase();
        return keywords.stream().anyMatch(haystack::contains);
    }
}
