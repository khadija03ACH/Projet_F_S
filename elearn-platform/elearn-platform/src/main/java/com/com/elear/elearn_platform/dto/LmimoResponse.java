package com.com.elear.elearn_platform.dto;

import java.util.List;

public class LmimoResponse {
    private boolean success;
    private List<SegmentDto> segments;

    public boolean isSuccess() { return success; }
    public void setSuccess(boolean success) { this.success = success; }

    public List<SegmentDto> getSegments() { return segments; }
    public void setSegments(List<SegmentDto> segments) { this.segments = segments; }

    public static class SegmentDto {
        private double start;
        private double end;
        private String text;

        public double getStart() { return start; }
        public void setStart(double start) { this.start = start; }

        public double getEnd() { return end; }
        public void setEnd(double end) { this.end = end; }

        public String getText() { return text; }
        public void setText(String text) { this.text = text; }
    }
}
