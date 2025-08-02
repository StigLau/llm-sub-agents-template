package com.example.webapp.service;

import com.example.libraries.string.StringLibrary;
import org.springframework.stereotype.Service;

import java.util.Map;

/**
 * Service layer for string operations.
 * Bridges the webapp with the string library.
 */
@Service
public class StringService {
    
    public String concatenate(String... strings) {
        return StringLibrary.concatenate(strings);
    }
    
    public String join(String delimiter, String... strings) {
        return StringLibrary.join(delimiter, strings);
    }
    
    public String processTemplate(String template, Map<String, String> values) {
        return StringLibrary.processTemplate(template, values);
    }
    
    public String safeTrim(String str) {
        return StringLibrary.safeTrim(str);
    }
    
    public boolean isEmpty(String str) {
        return StringLibrary.isEmpty(str);
    }
    
    public boolean isBlank(String str) {
        return StringLibrary.isBlank(str);
    }
    
    public String capitalize(String str) {
        return StringLibrary.capitalize(str);
    }
}