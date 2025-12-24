package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.dto.TranscriptSegmentDto;
import com.com.elear.elearn_platform.service.TranscriptService;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class TranscriptController {

    private final TranscriptService transcriptService;

    public TranscriptController(TranscriptService transcriptService) {
        this.transcriptService = transcriptService;
    }

    // GET /api/transcripts/{videoId}
    // → utilisé par Flutter
    @GetMapping("/transcripts/{videoId}")
    public List<TranscriptSegmentDto> getTranscriptForVideo(
            @PathVariable("videoId") Long videoId) throws IOException {
        return transcriptService.getOrGenerateTranscriptForVideo(videoId);
    }

    // POST /api/transcripts/{videoId}/test-import
    // → pour tester un import générique
    @PostMapping("/transcripts/{videoId}/test-import")
    public String testImport(@PathVariable("videoId") Long videoId) throws IOException {
        Path path = Paths.get("src/main/resources/transcripts/test_transcript.json");
        transcriptService.importTranscriptFromJson(videoId, path);
        return "Import OK pour video " + videoId;
    }

    // POST /api/transcripts/1/import
    @PostMapping("/transcripts/1/import")
    public String importVideo1() throws IOException {
        Path path = Paths.get("src/main/resources/transcripts/test_transcript.json");
        transcriptService.importTranscriptFromJson(1L, path);
        return "Import OK pour video 1";
    }

    // POST /api/transcripts/2/import
    @PostMapping("/transcripts/2/import")
    public String importVideo2() throws IOException {
        Path path = Paths.get("src/main/resources/transcripts/test_transcript.json");
        transcriptService.importTranscriptFromJson(2L, path);
        return "Import OK pour video 2";
    }
}
