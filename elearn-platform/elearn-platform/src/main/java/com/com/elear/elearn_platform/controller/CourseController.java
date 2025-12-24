package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.model.Video;
import com.com.elear.elearn_platform.repository.VideoRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/courses")
@CrossOrigin(origins = "*")
public class CourseController {

    private final VideoRepository videoRepository;

    public CourseController(VideoRepository videoRepository) {
        this.videoRepository = videoRepository;
    }

    // GET /api/courses/{id}/videos
    @GetMapping("/{id}/videos")
    public List<Video> getVideosForCourse(@PathVariable Long id) {
        return videoRepository.findByCourseIdOrderByOrderIndexAsc(id);
    }

    // ... ici tu peux déjà avoir d’autres endpoints (liste des cours, etc.)
}
