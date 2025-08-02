package com.example.libraries.string;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class StringLibraryTest {
    
    @Test
    @DisplayName("Concatenation should work correctly")
    void testConcatenation() {
        assertEquals("hello world", StringLibrary.concatenate("hello", " ", "world"));
        assertEquals("test", StringLibrary.concatenate("test"));
        assertEquals("", StringLibrary.concatenate());
        assertEquals("helloworld", StringLibrary.concatenate("hello", null, "world"));
    }
    
    @Test
    @DisplayName("Join should work with delimiter")
    void testJoin() {
        assertEquals("a,b,c", StringLibrary.join(",", "a", "b", "c"));
        assertEquals("a - b - c", StringLibrary.join(" - ", "a", "b", "c"));
        assertEquals("test", StringLibrary.join(",", "test"));
        assertEquals("", StringLibrary.join(","));
        assertEquals("a,c", StringLibrary.join(",", "a", null, "c"));
    }
    
    @Test
    @DisplayName("Template processing should substitute variables")
    void testTemplateProcessing() {
        Map<String, String> values = new HashMap<>();
        values.put("name", "John");
        values.put("age", "25");
        
        String template = "Hello ${name}, you are ${age} years old";
        String expected = "Hello John, you are 25 years old";
        
        assertEquals(expected, StringLibrary.processTemplate(template, values));
    }
    
    @Test
    @DisplayName("Template processing should handle missing variables")
    void testTemplateProcessingMissingVars() {
        Map<String, String> values = new HashMap<>();
        values.put("name", "John");
        
        String template = "Hello ${name}, you are ${age} years old";
        String expected = "Hello John, you are  years old";
        
        assertEquals(expected, StringLibrary.processTemplate(template, values));
    }
    
    @Test
    @DisplayName("Safe trim should handle null values")
    void testSafeTrim() {
        assertEquals("test", StringLibrary.safeTrim("  test  "));
        assertEquals("", StringLibrary.safeTrim(null));
        assertEquals("", StringLibrary.safeTrim("   "));
        assertEquals("test", StringLibrary.safeTrim("test"));
    }
    
    @Test
    @DisplayName("isEmpty should check for null and empty strings")
    void testIsEmpty() {
        assertTrue(StringLibrary.isEmpty(null));
        assertTrue(StringLibrary.isEmpty(""));
        assertFalse(StringLibrary.isEmpty("test"));
        assertFalse(StringLibrary.isEmpty(" "));
    }
    
    @Test
    @DisplayName("isBlank should check for null, empty, and whitespace strings")
    void testIsBlank() {
        assertTrue(StringLibrary.isBlank(null));
        assertTrue(StringLibrary.isBlank(""));
        assertTrue(StringLibrary.isBlank("   "));
        assertTrue(StringLibrary.isBlank("\t\n"));
        assertFalse(StringLibrary.isBlank("test"));
        assertFalse(StringLibrary.isBlank(" test "));
    }
    
    @Test
    @DisplayName("Capitalize should handle various cases")
    void testCapitalize() {
        assertEquals("Test", StringLibrary.capitalize("test"));
        assertEquals("Test", StringLibrary.capitalize("Test"));
        assertEquals("T", StringLibrary.capitalize("t"));
        assertEquals("", StringLibrary.capitalize(""));
        assertEquals(null, StringLibrary.capitalize(null));
        assertEquals("HELLO", StringLibrary.capitalize("hELLO"));
    }
}