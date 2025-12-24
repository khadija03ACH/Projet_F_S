package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.service.RecommendationService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class RecommendationController {

    private final RecommendationService recommendationService;

    public RecommendationController(RecommendationService recommendationService) {
        this.recommendationService = recommendationService;
    }

    // GET /api/courses/{id}/similar?limit=5
    @GetMapping("/courses/{id}/similar")
    public List<Course> getSimilarCourses(@PathVariable Long id,
                                          @RequestParam(defaultValue = "5") int limit) {
        return recommendationService.getSimilarCourses(id, limit);
    }

    // GET /api/users/{id}/recommendations?limit=10
    @GetMapping("/users/{id}/recommendations")
    public List<Course> getRecommendationsForUser(@PathVariable Long id,
                                                  @RequestParam(defaultValue = "10") int limit) {
        return recommendationService.getRecommendationsForUser(id, limit);
    }
}
