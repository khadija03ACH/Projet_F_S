package com.com.elear.elearn_platform.service;

import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.model.Enrollment;
import com.com.elear.elearn_platform.repository.CourseRepository;
import com.com.elear.elearn_platform.repository.EnrollmentRepository;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class RecommendationService {

    private final CourseRepository courseRepository;
    private final EnrollmentRepository enrollmentRepository;

    public RecommendationService(CourseRepository courseRepository,
                                 EnrollmentRepository enrollmentRepository) {
        this.courseRepository = courseRepository;
        this.enrollmentRepository = enrollmentRepository;
    }

    // Recommandations basées sur un cours (similarité de contenu)
    public List<Course> getSimilarCourses(Long courseId, int limit) {
        Course target = courseRepository.findById(courseId)
                .orElseThrow(() -> new RuntimeException("Course non trouvé"));

        List<Course> all = courseRepository.findAll();

        // Exclure le cours lui-même
        all = all.stream()
                .filter(c -> !c.getId().equals(courseId))
                .collect(Collectors.toList());

        // Calculer un score de similarité simple
        return all.stream()
                .sorted(Comparator.comparingDouble(
                        (Course c) -> -similarity(target, c)))
                .limit(limit)
                .collect(Collectors.toList());
    }

    // Recommandations pour un utilisateur (historique + similarité)
    public List<Course> getRecommendationsForUser(Long userId, int limit) {

        List<Enrollment> enrollments = enrollmentRepository.findByUserId(userId);
        if (enrollments.isEmpty()) {
            // Si aucun historique : renvoyer les cours les plus populaires (ici, juste les premiers)
            return courseRepository.findAll().stream()
                    .limit(limit)
                    .collect(Collectors.toList());
        }

        // Récupérer les cours déjà suivis
        Set<Long> enrolledCourseIds = enrollments.stream()
                .map(e -> e.getCourse().getId())
                .collect(Collectors.toSet());

        List<Course> allCourses = courseRepository.findAll();

        // On calcule un score pour chaque cours non encore suivi
        Map<Course, Double> scores = new HashMap<>();

        for (Course candidate : allCourses) {
            if (enrolledCourseIds.contains(candidate.getId())) {
                continue; // ne pas recommander un cours déjà suivi
            }

            double maxSim = 0.0;

            for (Enrollment e : enrollments) {
                Course taken = e.getCourse();
                double sim = similarity(taken, candidate);
                if (sim > maxSim) {
                    maxSim = sim;
                }
            }

            if (maxSim > 0) {
                scores.put(candidate, maxSim);
            }
        }

        // Trier par score décroissant
        return scores.entrySet().stream()
                .sorted(Map.Entry.<Course, Double>comparingByValue().reversed())
                .limit(limit)
                .map(Map.Entry::getKey)
                .collect(Collectors.toList());
    }

    // Similarité très simple basée sur les tags, la catégorie et le niveau
    private double similarity(Course a, Course b) {
        double score = 0.0;

        if (a.getCategory() != null && a.getCategory().equalsIgnoreCase(b.getCategory())) {
            score += 1.0;
        }
        if (a.getLevel() != null && a.getLevel().equalsIgnoreCase(b.getLevel())) {
            score += 0.5;
        }

        Set<String> tagsA = toTagSet(a.getTags());
        Set<String> tagsB = toTagSet(b.getTags());

        if (!tagsA.isEmpty() && !tagsB.isEmpty()) {
            long common = tagsA.stream()
                    .filter(tagsB::contains)
                    .count();
            score += common * 0.3; // chaque tag commun ajoute 0.3
        }

        return score;
    }

    private Set<String> toTagSet(String tags) {
        if (tags == null || tags.isBlank()) {
            return Collections.emptySet();
        }
        return Arrays.stream(tags.split(","))
                .map(String::trim)
                .map(String::toLowerCase)
                .collect(Collectors.toSet());
    }
}
