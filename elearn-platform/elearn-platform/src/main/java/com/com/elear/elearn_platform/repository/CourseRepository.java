package com.com.elear.elearn_platform.repository;

import com.com.elear.elearn_platform.model.Course;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CourseRepository extends JpaRepository<Course, Long> {
    // Tu peux ajouter des méthodes de recherche personnalisées plus tard
}