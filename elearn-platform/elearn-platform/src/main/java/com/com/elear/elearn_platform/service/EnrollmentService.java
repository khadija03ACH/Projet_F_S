package com.com.elear.elearn_platform.service;

import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.model.Enrollment;
import com.com.elear.elearn_platform.model.User;
import com.com.elear.elearn_platform.repository.CourseRepository;
import com.com.elear.elearn_platform.repository.EnrollmentRepository;
import com.com.elear.elearn_platform.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class EnrollmentService {

    private final EnrollmentRepository enrollmentRepository;
    private final UserRepository userRepository;
    private final CourseRepository courseRepository;

    public EnrollmentService(EnrollmentRepository enrollmentRepository,
                             UserRepository userRepository,
                             CourseRepository courseRepository) {
        this.enrollmentRepository = enrollmentRepository;
        this.userRepository = userRepository;
        this.courseRepository = courseRepository;
    }

    public Enrollment enrollUserToCourse(Long userId, Long courseId) {

        if (enrollmentRepository.findByUserIdAndCourseId(userId, courseId).isPresent()) {
            throw new RuntimeException("Utilisateur déjà inscrit à ce cours");
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("User non trouvé"));

        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new RuntimeException("Course non trouvé"));

        Enrollment enrollment = new Enrollment();
        enrollment.setUser(user);
        enrollment.setCourse(course);
        enrollment.setEnrollmentDate(LocalDateTime.now());
        enrollment.setProgressPercentage(0.0);
        enrollment.setCompleted(false);

        return enrollmentRepository.save(enrollment);
    }

    public List<Enrollment> getEnrollmentsForUser(Long userId) {
        return enrollmentRepository.findByUserId(userId);
    }
}
