package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.dto.ChatRequest;
import com.com.elear.elearn_platform.dto.ChatResponse;
import com.com.elear.elearn_platform.service.ChatService;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class ChatController {

    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    // POST /api/chat
    @PostMapping("/chat")
    public ChatResponse chat(@RequestBody ChatRequest request) {
        return chatService.chat(request);
    }
}
