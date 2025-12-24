package com.com.elear.elearn_platform.config;

import com.com.elear.elearn_platform.model.Course;
import com.com.elear.elearn_platform.model.Video;
import com.com.elear.elearn_platform.model.TranscriptSegment;
import com.com.elear.elearn_platform.repository.CourseRepository;
import com.com.elear.elearn_platform.repository.VideoRepository;
import com.com.elear.elearn_platform.repository.TranscriptSegmentRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.Arrays;

@Component
public class DataLoader implements CommandLineRunner {

    private final CourseRepository courseRepository;
    private final VideoRepository videoRepository;
    private final TranscriptSegmentRepository transcriptSegmentRepository;

    public DataLoader(CourseRepository courseRepository,
                      VideoRepository videoRepository,
                      TranscriptSegmentRepository transcriptSegmentRepository) {
        this.courseRepository = courseRepository;
        this.videoRepository = videoRepository;
        this.transcriptSegmentRepository = transcriptSegmentRepository;
    }

    @Override
    public void run(String... args) throws Exception {

        // Évite de recréer les mêmes données à chaque redémarrage
        if (courseRepository.count() > 0) {
            return;
        }

        // ----- Cours 1 : Flutter pour débutants -----
        Course flutterCourse = new Course();
        flutterCourse.setTitle("Flutter pour débutants");
        flutterCourse.setDescription("Apprends à créer des applications mobiles avec Flutter.");
        flutterCourse.setLevel("Débutant");
        flutterCourse.setLanguage("Français");
        flutterCourse.setCategory("Programmation");
        // même image que dans tes mocks Flutter
        flutterCourse.setThumbnailUrl("https://images.unsplash.com/photo-1518770660439-4636190af475");
        flutterCourse.setTags("flutter,dart,mobile,android");

        courseRepository.save(flutterCourse);

        Video v1 = new Video();
        v1.setTitle("Introduction à Flutter");
        v1.setVideoUrl("assets/videos/test.mp4");
        v1.setOrderIndex(1);
        v1.setCourse(flutterCourse);

        Video v2 = new Video();
        v2.setTitle("Installer l'environnement");
        v2.setVideoUrl("assets/videos/flutter_test.mp4");
        v2.setOrderIndex(2);
        v2.setCourse(flutterCourse);

        videoRepository.saveAll(Arrays.asList(v1, v2));

        TranscriptSegment s1 = new TranscriptSegment();
        s1.setVideo(v1);
        s1.setStartTime(0.0);
        s1.setEndTime(5.0);
        s1.setText("Bienvenue dans ce cours sur Flutter.");

        TranscriptSegment s2 = new TranscriptSegment();
        s2.setVideo(v1);
        s2.setStartTime(5.0);
        s2.setEndTime(10.0);
        s2.setText("Dans cette vidéo, nous allons voir les bases de Flutter.");

        transcriptSegmentRepository.saveAll(Arrays.asList(s1, s2));

        // ----- Cours 2 : Spring Boot pour débutants -----
        Course springCourse = new Course();
        springCourse.setTitle("Spring Boot pour débutants");
        springCourse.setDescription("Découvre comment créer des APIs REST avec Spring Boot.");
        springCourse.setLevel("Débutant");
        springCourse.setLanguage("Français");
        springCourse.setCategory("Programmation");
        springCourse.setThumbnailUrl("https://images.unsplash.com/photo-1555949963-ff9fe0c870eb");
        springCourse.setTags("spring,java,backend,api");

        courseRepository.save(springCourse);

        Video sv1 = new Video();
        sv1.setTitle("Introduction à Spring Boot");
        sv1.setVideoUrl("assets/videos/flutter_package.mp4");
        sv1.setOrderIndex(1);
        sv1.setCourse(springCourse);

        Video sv2 = new Video();
        sv2.setTitle("Créer une première API REST");
        sv2.setVideoUrl("assets/videos/flutter_package.mp4");
        sv2.setOrderIndex(2);
        sv2.setCourse(springCourse);

        videoRepository.saveAll(Arrays.asList(sv1, sv2));

        // ----- Cours 3 : UX Design pour le web -----
        Course uxCourse = new Course();
        uxCourse.setTitle("UX Design pour le web");
        uxCourse.setDescription("Apprends les bases de l'UX/UI pour concevoir des interfaces web.");
        uxCourse.setLevel("Intermédiaire");
        uxCourse.setLanguage("Français");
        uxCourse.setCategory("Design");
        uxCourse.setThumbnailUrl("https://images.unsplash.com/photo-1553877522-43269d4ea984");
        uxCourse.setTags("ux,ui,design,web");

        courseRepository.save(uxCourse);

        Video uxV1 = new Video();
        uxV1.setTitle("Principes de base de l'UX");
        uxV1.setVideoUrl("assets/videos/flutter_test.mp4");
        uxV1.setOrderIndex(1);
        uxV1.setCourse(uxCourse);

        Video uxV2 = new Video();
        uxV2.setTitle("Créer une maquette");
        uxV2.setVideoUrl("assets/videos/flutter_test.mp4");
        uxV2.setOrderIndex(2);
        uxV2.setCourse(uxCourse);

        videoRepository.saveAll(Arrays.asList(uxV1, uxV2));
    }
}
