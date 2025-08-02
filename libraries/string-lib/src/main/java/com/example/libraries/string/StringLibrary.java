package com.example.libraries.string;

import java.util.Arrays;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * String manipulation library providing text processing utilities.
 * This library is managed by the string-library-agent.
 */
public class StringLibrary {
    
    /**
     * Concatenates multiple strings efficiently.
     * Null values are treated as empty strings.
     * @param strings varargs of strings to concatenate
     * @return concatenated result
     */
    public static String concatenate(String... strings) {
        if (strings == null || strings.length == 0) {
            return "";
        }
        
        return Arrays.stream(strings)
                .filter(Objects::nonNull)
                .collect(Collectors.joining());
    }
    
    /**
     * Joins strings with a delimiter.
     * @param delimiter separator between strings
     * @param strings strings to join
     * @return joined string
     */
    public static String join(String delimiter, String... strings) {
        if (strings == null || strings.length == 0) {
            return "";
        }
        
        return Arrays.stream(strings)
                .filter(Objects::nonNull)
                .collect(Collectors.joining(delimiter));
    }
    
    /**
     * Processes template with variable substitution.
     * Variables in template are marked with ${key} syntax.
     * @param template template string with variables
     * @param values map of variable values
     * @return processed template
     */
    public static String processTemplate(String template, Map<String, String> values) {
        if (template == null) {
            return "";
        }
        
        String result = template;
        for (Map.Entry<String, String> entry : values.entrySet()) {
            String placeholder = "${" + entry.getKey() + "}";
            String value = entry.getValue() != null ? entry.getValue() : "";
            result = result.replace(placeholder, value);
        }
        
        // Handle missing variables by replacing with empty string
        result = result.replaceAll("\\$\\{[^}]*\\}", "");
        
        return result;
    }
    
    /**
     * Safely trims a string, handling null values.
     * @param str string to trim
     * @return trimmed string or empty string if null
     */
    public static String safeTrim(String str) {
        return str != null ? str.trim() : "";
    }
    
    /**
     * Checks if a string is null or empty.
     * @param str string to check
     * @return true if string is null or empty
     */
    public static boolean isEmpty(String str) {
        return str == null || str.isEmpty();
    }
    
    /**
     * Checks if a string is null, empty, or contains only whitespace.
     * @param str string to check
     * @return true if string is blank
     */
    public static boolean isBlank(String str) {
        return str == null || str.trim().isEmpty();
    }
    
    /**
     * Capitalizes the first letter of a string.
     * @param str string to capitalize
     * @return string with first letter capitalized
     */
    public static String capitalize(String str) {
        if (isEmpty(str)) {
            return str;
        }
        
        if (str.length() == 1) {
            return str.toUpperCase();
        }
        
        return str.substring(0, 1).toUpperCase() + str.substring(1);
    }
}