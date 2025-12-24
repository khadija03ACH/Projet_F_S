package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.dto.EnrollmentRequest;
import com.com.elear.elearn_platform.model.Enrollment;
import com.com.elear.elearn_platform.service.EnrollmentService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/enrollments")
@CrossOrigin(origins = "*")
public class EnrollmentController {

    private final EnrollmentService enrollmentService;

    public EnrollmentController(EnrollmentService enrollmentService) {
        this.enrollmentService = enrollmentService;
    }

    // POST /api/enrollments
    @PostMapping
    public Enrollment enroll(@RequestBody EnrollmentRequest request) {
        return enrollmentService.enrollUserToCourse(request.getUserId(), request.getCourseId());
    }

    // GET /api/enrollments/user/{userId}
    @GetMapping("/user/{userId}")
    public List<Enrollment> getEnrollmentsForUser(@PathVariable Long userId) {
        return enrollmentService.getEnrollmentsForUser(userId);
    }
}
