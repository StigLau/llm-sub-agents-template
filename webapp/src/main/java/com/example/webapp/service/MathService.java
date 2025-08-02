package com.example.webapp.service;

import com.example.libraries.math.MathLibrary;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * Service layer for mathematical operations.
 * Bridges the webapp with the math library.
 */
@Service
public class MathService {
    
    public double add(double a, double b) {
        return MathLibrary.add(a, b);
    }
    
    public double subtract(double a, double b) {
        return MathLibrary.subtract(a, b);
    }
    
    public double multiply(double a, double b) {
        return MathLibrary.multiply(a, b);
    }
    
    public double divide(double a, double b) {
        return MathLibrary.divide(a, b);
    }
    
    public double batchAdd(List<Double> numbers) {
        return MathLibrary.batchAdd(numbers);
    }
    
    public double average(List<Double> numbers) {
        return MathLibrary.average(numbers);
    }
}