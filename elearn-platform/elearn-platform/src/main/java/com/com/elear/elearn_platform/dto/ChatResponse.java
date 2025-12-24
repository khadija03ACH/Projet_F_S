package com.com.elear.elearn_platform.dto;

import com.com.elear.elearn_platform.model.Course;

import java.util.List;

public class ChatResponse {

    private String answer;

    // Liste de cours que le bot propose (peut être vide)
    private List<Course> suggestedCourses;

    public ChatResponse() {
    }

    public ChatResponse(String answer, List<Course> suggestedCourses) {
        this.answer = answer;
        this.suggestedCourses = suggestedCourses;
    }

    public String getAnswer() {
        return answer;
    }

    public void setAnswer(String answer) {
        this.answer = answer;
    }

    public List<Course> getSuggestedCourses() {
        return suggestedCourses;
    }

    public void setSuggestedCourses(List<Course> suggestedCourses) {
        this.suggestedCourses = suggestedCourses;
    }
}
