package com.example.webapp.controller;

import com.example.webapp.service.MathService;
import com.example.webapp.service.StringService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Arrays;
import java.util.Map;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ApiController.class)
class ApiControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @MockBean
    private MathService mathService;
    
    @MockBean
    private StringService stringService;
    
    @Autowired
    private ObjectMapper objectMapper;
    
    @Test
    void testAddEndpoint() throws Exception {
        when(mathService.add(2.0, 3.0)).thenReturn(5.0);
        
        Map<String, Double> request = Map.of("a", 2.0, "b", 3.0);
        
        mockMvc.perform(post("/api/math/add")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(content().string("5.0"));
    }
    
    @Test
    void testConcatenateEndpoint() throws Exception {
        when(stringService.concatenate(any(String[].class))).thenReturn("hello world");
        
        Map<String, String[]> request = Map.of("strings", new String[]{"hello", " ", "world"});
        
        mockMvc.perform(post("/api/string/concatenate")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(content().string("hello world"));
    }
    
    @Test
    void testFormattedCalculationEndpoint() throws Exception {
        when(mathService.add(2.0, 3.0)).thenReturn(5.0);
        when(stringService.processTemplate(any(String.class), any(Map.class)))
                .thenReturn("2.0 add 3.0 = 5.0");
        
        Map<String, Object> request = Map.of(
            "a", 2.0,
            "b", 3.0,
            "operation", "add"
        );
        
        mockMvc.perform(post("/api/combined/formatted-calculation")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(content().string("2.0 add 3.0 = 5.0"));
    }
}