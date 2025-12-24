package com.com.elear.elearn_platform.repository;

import com.com.elear.elearn_platform.model.TranscriptSegment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TranscriptSegmentRepository extends JpaRepository<TranscriptSegment, Long> {

    // Récupérer tous les segments d'une vidéo, triés par temps de début
    List<TranscriptSegment> findByVideoIdOrderByStartTimeAsc(Long videoId);
}
