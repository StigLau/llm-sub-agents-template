package com.example.libraries.math;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class MathLibraryTest {
    
    @Test
    @DisplayName("Basic addition should work correctly")
    void testAddition() {
        assertEquals(5.0, MathLibrary.add(2.0, 3.0), 0.001);
        assertEquals(-1.0, MathLibrary.add(2.0, -3.0), 0.001);
        assertEquals(0.0, MathLibrary.add(0.0, 0.0), 0.001);
    }
    
    @Test
    @DisplayName("Basic subtraction should work correctly")
    void testSubtraction() {
        assertEquals(1.0, MathLibrary.subtract(3.0, 2.0), 0.001);
        assertEquals(5.0, MathLibrary.subtract(2.0, -3.0), 0.001);
        assertEquals(0.0, MathLibrary.subtract(5.0, 5.0), 0.001);
    }
    
    @Test
    @DisplayName("Basic multiplication should work correctly")
    void testMultiplication() {
        assertEquals(6.0, MathLibrary.multiply(2.0, 3.0), 0.001);
        assertEquals(-6.0, MathLibrary.multiply(2.0, -3.0), 0.001);
        assertEquals(0.0, MathLibrary.multiply(0.0, 5.0), 0.001);
    }
    
    @Test
    @DisplayName("Division should work correctly")
    void testDivision() {
        assertEquals(2.0, MathLibrary.divide(6.0, 3.0), 0.001);
        assertEquals(-2.0, MathLibrary.divide(6.0, -3.0), 0.001);
        assertEquals(0.0, MathLibrary.divide(0.0, 5.0), 0.001);
    }
    
    @Test
    @DisplayName("Division by zero should throw exception")
    void testDivisionByZero() {
        assertThrows(ArithmeticException.class, () -> {
            MathLibrary.divide(10.0, 0.0);
        });
    }
    
    @Test
    @DisplayName("Batch operations should process lists correctly")
    void testBatchOperations() {
        List<Double> numbers = Arrays.asList(1.0, 2.0, 3.0, 4.0, 5.0);
        assertEquals(15.0, MathLibrary.batchAdd(numbers), 0.001);
        assertEquals(3.0, MathLibrary.average(numbers), 0.001);
    }
    
    @Test
    @DisplayName("Average of empty list should throw exception")
    void testAverageEmptyList() {
        assertThrows(IllegalArgumentException.class, () -> {
            MathLibrary.average(Arrays.asList());
        });
    }
}