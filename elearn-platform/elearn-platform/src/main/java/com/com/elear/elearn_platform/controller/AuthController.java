package com.com.elear.elearn_platform.controller;

import com.com.elear.elearn_platform.dto.AuthRequest;
import com.com.elear.elearn_platform.dto.AuthResponse;
import com.com.elear.elearn_platform.dto.UserRegistrationRequest;
import com.com.elear.elearn_platform.model.User;
import com.com.elear.elearn_platform.repository.UserRepository;
import com.com.elear.elearn_platform.security.JwtService;
import com.com.elear.elearn_platform.security.CustomUserDetailsService;
import com.com.elear.elearn_platform.service.UserService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;
    private final UserService userService;
    private final CustomUserDetailsService userDetailsService;
    private final UserRepository userRepository;

    public AuthController(AuthenticationManager authenticationManager,
                          JwtService jwtService,
                          UserService userService,
                          CustomUserDetailsService userDetailsService,
                          UserRepository userRepository) {
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
        this.userService = userService;
        this.userDetailsService = userDetailsService;
        this.userRepository = userRepository;
    }

    // POST /api/auth/register
    @PostMapping("/register")
    public AuthResponse register(@RequestBody UserRegistrationRequest request) {
        User user = new User();
        user.setFullName(request.getFullName());
        user.setEmail(request.getEmail());
        user.setPassword(request.getPassword());
        user.setRole("STUDENT");

        User saved = userService.registerUser(user);

        var userDetails = userDetailsService.loadUserByUsername(saved.getEmail());
        String token = jwtService.generateToken(userDetails);

        return new AuthResponse(token, saved.getId(), saved.getFullName(), saved.getRole());
    }

    // POST /api/auth/login
    @PostMapping("/login")
    public AuthResponse login(@RequestBody AuthRequest request) {
        Authentication auth = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        request.getEmail(),
                        request.getPassword()
                )
        );

        if (!auth.isAuthenticated()) {
            throw new RuntimeException("Identifiants invalides");
        }

        var userDetails = userDetailsService.loadUserByUsername(request.getEmail());
        String token = jwtService.generateToken(userDetails);

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("User not found"));

        return new AuthResponse(token, user.getId(), user.getFullName(), user.getRole());
    }
}
