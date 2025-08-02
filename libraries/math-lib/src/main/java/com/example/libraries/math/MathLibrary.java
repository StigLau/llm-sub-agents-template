package com.example.libraries.math;

import java.util.List;

/**
 * Mathematical operations library providing basic and advanced calculations.
 * This library is managed by the math-library-agent.
 */
public class MathLibrary {
    
    /**
     * Adds two numbers with overflow checking.
     * @param a first number
     * @param b second number
     * @return sum of a and b
     * @throws ArithmeticException if overflow occurs
     */
    public static double add(double a, double b) {
        double result = a + b;
        if (Double.isInfinite(result)) {
            throw new ArithmeticException("Addition overflow");
        }
        return result;
    }
    
    /**
     * Subtracts b from a.
     * @param a minuend
     * @param b subtrahend
     * @return difference
     */
    public static double subtract(double a, double b) {
        return add(a, -b);
    }
    
    /**
     * Multiplies two numbers.
     * @param a first factor
     * @param b second factor
     * @return product
     */
    public static double multiply(double a, double b) {
        double result = a * b;
        if (Double.isInfinite(result)) {
            throw new ArithmeticException("Multiplication overflow");
        }
        return result;
    }
    
    /**
     * Divides a by b.
     * @param a dividend
     * @param b divisor
     * @return quotient
     * @throws ArithmeticException if b is zero
     */
    public static double divide(double a, double b) {
        if (b == 0) {
            throw new ArithmeticException("Division by zero");
        }
        return a / b;
    }
    
    /**
     * Performs batch addition on a list of numbers.
     * @param numbers list of numbers to sum
     * @return sum of all numbers
     */
    public static double batchAdd(List<Double> numbers) {
        return numbers.stream()
                .reduce(0.0, MathLibrary::add);
    }
    
    /**
     * Calculates the average of a list of numbers.
     * @param numbers list of numbers
     * @return average value
     */
    public static double average(List<Double> numbers) {
        if (numbers.isEmpty()) {
            throw new IllegalArgumentException("Cannot calculate average of empty list");
        }
        return batchAdd(numbers) / numbers.size();
    }
}