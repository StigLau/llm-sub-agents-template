package com.example.webapp.controller;

import com.example.webapp.service.MathService;
import com.example.webapp.service.StringService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * REST API controller providing access to library functions.
 * This is managed by the java-main-agent.
 */
@RestController
@RequestMapping("/api")
public class ApiController {
    
    private final MathService mathService;
    private final StringService stringService;
    
    @Autowired
    public ApiController(MathService mathService, StringService stringService) {
        this.mathService = mathService;
        this.stringService = stringService;
    }
    
    // Math API endpoints
    
    @PostMapping("/math/add")
    public ResponseEntity<Double> add(@RequestBody Map<String, Double> request) {
        try {
            double a = request.get("a");
            double b = request.get("b");
            double result = mathService.add(a, b);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/math/subtract")
    public ResponseEntity<Double> subtract(@RequestBody Map<String, Double> request) {
        try {
            double a = request.get("a");
            double b = request.get("b");
            double result = mathService.subtract(a, b);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/math/multiply")
    public ResponseEntity<Double> multiply(@RequestBody Map<String, Double> request) {
        try {
            double a = request.get("a");
            double b = request.get("b");
            double result = mathService.multiply(a, b);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/math/divide")
    public ResponseEntity<Double> divide(@RequestBody Map<String, Double> request) {
        try {
            double a = request.get("a");
            double b = request.get("b");
            double result = mathService.divide(a, b);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/math/batch-add")
    public ResponseEntity<Double> batchAdd(@RequestBody Map<String, List<Double>> request) {
        try {
            List<Double> numbers = request.get("numbers");
            double result = mathService.batchAdd(numbers);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/math/average")
    public ResponseEntity<Double> average(@RequestBody Map<String, List<Double>> request) {
        try {
            List<Double> numbers = request.get("numbers");
            double result = mathService.average(numbers);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    // String API endpoints
    
    @PostMapping("/string/concatenate")
    public ResponseEntity<String> concatenate(@RequestBody Map<String, String[]> request) {
        try {
            String[] strings = request.get("strings");
            String result = stringService.concatenate(strings);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/string/join")
    public ResponseEntity<String> join(@RequestBody Map<String, Object> request) {
        try {
            String delimiter = (String) request.get("delimiter");
            String[] strings = ((List<String>) request.get("strings")).toArray(new String[0]);
            String result = stringService.join(delimiter, strings);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/string/process-template")
    public ResponseEntity<String> processTemplate(@RequestBody Map<String, Object> request) {
        try {
            String template = (String) request.get("template");
            Map<String, String> values = (Map<String, String>) request.get("values");
            String result = stringService.processTemplate(template, values);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    @PostMapping("/string/capitalize")
    public ResponseEntity<String> capitalize(@RequestBody Map<String, String> request) {
        try {
            String str = request.get("string");
            String result = stringService.capitalize(str);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
    
    // Combined operations demonstrating multi-library coordination
    
    @PostMapping("/combined/formatted-calculation")
    public ResponseEntity<String> formattedCalculation(@RequestBody Map<String, Object> request) {
        try {
            double a = ((Number) request.get("a")).doubleValue();
            double b = ((Number) request.get("b")).doubleValue();
            String operation = (String) request.get("operation");
            
            double result;
            switch (operation.toLowerCase()) {
                case "add":
                    result = mathService.add(a, b);
                    break;
                case "subtract":
                    result = mathService.subtract(a, b);
                    break;
                case "multiply":
                    result = mathService.multiply(a, b);
                    break;
                case "divide":
                    result = mathService.divide(a, b);
                    break;
                default:
                    return ResponseEntity.badRequest().build();
            }
            
            // Format the result using string library
            String template = "${a} ${operation} ${b} = ${result}";
            Map<String, String> values = Map.of(
                "a", String.valueOf(a),
                "b", String.valueOf(b),
                "operation", operation,
                "result", String.valueOf(result)
            );
            
            String formattedResult = stringService.processTemplate(template, values);
            return ResponseEntity.ok(formattedResult);
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }
}