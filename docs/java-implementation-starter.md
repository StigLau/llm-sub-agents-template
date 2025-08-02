# Java Implementation Starter Code and Test Cases

## Project Structure (pom.xml)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <groupId>com.example</groupId>
    <artifactId>ai-managed-app</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>
    
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.0</version>
    </parent>
    
    <modules>
        <module>webapp</module>
        <module>libraries/math-lib</module>
        <module>libraries/string-lib</module>
    </modules>
    
    <properties>
        <java.version>17</java.version>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
    </properties>
</project>
```

## Math Library Implementation

### libraries/math-lib/pom.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>com.example</groupId>
        <artifactId>ai-managed-app</artifactId>
        <version>1.0.0</version>
        <relativePath>../../pom.xml</relativePath>
    </parent>
    
    <artifactId>math-lib</artifactId>
    
    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
```

### MathLibrary.java
```java
package com.example.libraries.math;

import java.util.List;
import java.util.stream.Collectors;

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
```

### MathLibraryTest.java
```java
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
}
```

## String Library Implementation

### libraries/string-lib/pom.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>com.example</groupId>
        <artifactId>ai-managed-app</artifactId>
        <version>1.0.0</version>
        <relativePath>../../pom.xml</relativePath>
    </parent>
    
    <artifactId>string-lib</artifactId>
    
    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
```

### StringLibrary.java
```java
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
                .collect(Collectors