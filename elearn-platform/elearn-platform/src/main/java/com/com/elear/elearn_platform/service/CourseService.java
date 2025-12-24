package com.com.elear.elearn_platform.service;

import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.model.Video;
import com.com.elear.elearn_platform.repository.CourseRepository;
import com.com.elear.elearn_platform.repository.VideoRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CourseService {

    private final CourseRepository courseRepository;
    private final VideoRepository videoRepository;

    public CourseService(CourseRepository courseRepository, VideoRepository videoRepository) {
        this.courseRepository = courseRepository;
        this.videoRepository = videoRepository;
    }

    public List<Course> getAllCourses() {
        return courseRepository.findAll();
    }

    public Course getCourseById(Long id) {
        return courseRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Course not found with id: " + id));
    }

    public List<Video> getVideosForCourse(Long courseId) {
        return videoRepository.findByCourseIdOrderByOrderIndexAsc(courseId);
    }
}
