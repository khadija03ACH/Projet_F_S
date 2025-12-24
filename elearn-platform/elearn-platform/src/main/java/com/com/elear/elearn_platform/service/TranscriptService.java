package com.com.elear.elearn_platform.service;

import com.com.elear.elearn_platform.dto.TranscriptSegmentDto;
import com.com.elear.elearn_platform.model.TranscriptSegment;
import com.com.elear.elearn_platform.model.Video;
import com.com.elear.elearn_platform.repository.TranscriptSegmentRepository;
import com.com.elear.elearn_platform.repository.VideoRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.io.FileSystemResource;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;

@Service
public class TranscriptService {

    private final TranscriptSegmentRepository transcriptSegmentRepository;
    private final VideoRepository videoRepository;
    private final ObjectMapper objectMapper;

    // --- LMIMO ---
    private final RestTemplate restTemplate = new RestTemplate();
    private static final String LMIMO_URL = "http://localhost:9000/transcribe";

    public TranscriptService(TranscriptSegmentRepository transcriptSegmentRepository,
                             VideoRepository videoRepository,
                             ObjectMapper objectMapper) {
        this.transcriptSegmentRepository = transcriptSegmentRepository;
        this.videoRepository = videoRepository;
        this.objectMapper = objectMapper;
    }

    /** Récupère les segments pour une vidéo, triés, et les mappe en DTO */
    public List<TranscriptSegmentDto> getTranscriptForVideo(Long videoId) {
        List<TranscriptSegment> entities =
                transcriptSegmentRepository.findByVideoIdOrderByStartTimeAsc(videoId);

        return entities.stream()
                .map(s -> new TranscriptSegmentDto(
                        s.getStartTime(),
                        s.getEndTime(),
                        s.getText()
                ))
                .toList();
    }

    /**
     * Importe un transcript depuis un fichier JSON de la forme :
     * [
     *   { "start": 0.0, "end": 2.5, "text": "..." },
     *   ...
     * ]
     */
    @Transactional
    public void importTranscriptFromJson(Long videoId, Path jsonFile) throws IOException {
        String content = Files.readString(jsonFile, StandardCharsets.UTF_8);

        List<Map<String, Object>> segments = objectMapper.readValue(
                content, new TypeReference<List<Map<String, Object>>>() {});

        Video video = videoRepository.findById(videoId)
                .orElseThrow(() -> new RuntimeException("Video not found with id " + videoId));

        // Supprimer l’ancienne transcription
        transcriptSegmentRepository
                .findByVideoIdOrderByStartTimeAsc(videoId)
                .forEach(transcriptSegmentRepository::delete);

        for (Map<String, Object> seg : segments) {
            double start = ((Number) seg.get("start")).doubleValue();
            double end   = ((Number) seg.get("end")).doubleValue();
            String text  = (String) seg.get("text");

            TranscriptSegment ts = new TranscriptSegment();
            ts.setStartTime(start);
            ts.setEndTime(end);
            ts.setText(text);
            ts.setVideo(video);

            transcriptSegmentRepository.save(ts);
        }
    }

    /**
     * Soit on renvoie les segments déjà présents,
     * soit on appelle LMIMO pour les générer, les importer, puis on renvoie.
     */
    public List<TranscriptSegmentDto> getOrGenerateTranscriptForVideo(Long videoId) throws IOException {
        // 1. Vérifier s’il existe déjà des segments
        List<TranscriptSegment> existing =
                transcriptSegmentRepository.findByVideoIdOrderByStartTimeAsc(videoId);

        if (!existing.isEmpty()) {
            return existing.stream()
                    .map(s -> new TranscriptSegmentDto(
                            s.getStartTime(),
                            s.getEndTime(),
                            s.getText()
                    ))
                    .toList();
        }

        // 2. Sinon : appeler LMIMO pour générer le JSON, l’importer, puis relire
        Path tempJson = callLmimoAndSaveJson(videoId);
        importTranscriptFromJson(videoId, tempJson);

        List<TranscriptSegment> created =
                transcriptSegmentRepository.findByVideoIdOrderByStartTimeAsc(videoId);

        return created.stream()
                .map(s -> new TranscriptSegmentDto(
                        s.getStartTime(),
                        s.getEndTime(),
                        s.getText()
                ))
                .toList();
    }

    /**
     * Appel LMIMO : on envoie le fichier vidéo,
     * on reçoit un JSON { success, segments: [...] }
     * qu'on convertit en [ { start, end, text }, ... ].
     */
    private Path callLmimoAndSaveJson(Long videoId) throws IOException {
        Video video = videoRepository.findById(videoId)
                .orElseThrow(() -> new RuntimeException("Video not found with id " + videoId));

        // 1) préparer la requête multipart avec le fichier vidéo
        FileSystemResource videoResource = new FileSystemResource(video.getVideoUrl());

        MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
        body.add("file", videoResource);

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.MULTIPART_FORM_DATA);

        HttpEntity<MultiValueMap<String, Object>> requestEntity =
                new HttpEntity<>(body, headers);

        // 2) appel HTTP vers LMIMO
        ResponseEntity<String> response = restTemplate.postForEntity(
                LMIMO_URL, requestEntity, String.class);

        if (!response.getStatusCode().is2xxSuccessful() || response.getBody() == null) {
            throw new RuntimeException("Erreur LMIMO: " + response.getStatusCode());
        }

        String lmimoJson = response.getBody(); // JSON complet { success, segments: [...] }

        // 3) parser le JSON LMIMO
        var rootNode = objectMapper.readTree(lmimoJson);

        // récupérer le tableau segments
        var segmentsNode = rootNode.get("segments");
        if (segmentsNode == null || !segmentsNode.isArray()) {
            throw new RuntimeException("Format LMIMO invalide: 'segments' manquant");
        }

        // 4) construire un tableau simple [ {start,end,text}, ... ]
        var simpleArray = objectMapper.createArrayNode();

        for (var seg : segmentsNode) {
            var obj = objectMapper.createObjectNode();
            obj.put("start", seg.get("start").asDouble());
            obj.put("end", seg.get("end").asDouble());
            obj.put("text", seg.get("text").asText());
            simpleArray.add(obj);
        }

        // 5) sérialiser ce tableau
        String simpleJson = objectMapper.writeValueAsString(simpleArray);

        // 6) l’écrire dans un fichier temporaire
        Path tempFile = Files.createTempFile("lmimo_transcript_video_" + videoId, ".json");
        Files.writeString(tempFile, simpleJson, StandardCharsets.UTF_8);

        return tempFile;
    }
}
