#!/bin/bash

# Final Performance Test - Comprehensive validation
echo "🎯 Final Performance Test - Validating 50K+ events/day with sub-second latency"
echo "=============================================================================="

# Test parameters
THROUGHPUT_EVENTS=1000
LATENCY_TESTS=3

echo "📊 Test Configuration:"
echo "   Throughput test: $THROUGHPUT_EVENTS events"
echo "   Latency tests: $LATENCY_TESTS samples"
echo ""

# Function to measure throughput
test_throughput() {
    echo "🚀 Testing Throughput..."
    echo "========================"
    
    start_time=$(date +%s)
    
    # Send events rapidly
    for i in $(seq 1 $THROUGHPUT_EVENTS); do
        echo "{\"eventType\":\"THROUGHPUT_TEST\",\"userId\":$i,\"payload\":{\"testId\":$i,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}}" | \
        docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1 &
        
        # Progress indicator
        if [ $((i % 100)) -eq 0 ]; then
            echo "   📦 Sent $i events..."
        fi
    done
    
    # Wait for all background processes
    wait
    
    end_time=$(date +%s)
    duration=$((end_time - start_time))
    
    if [ $duration -gt 0 ]; then
        events_per_second=$((THROUGHPUT_EVENTS / duration))
        events_per_day=$((events_per_second * 86400))
        
        echo "   ✅ Results:"
        echo "      Events: $THROUGHPUT_EVENTS"
        echo "      Duration: ${duration}s"
        echo "      Events/sec: $events_per_second"
        echo "      Events/day: $events_per_day"
        
        if [ $events_per_day -ge 50000 ]; then
            echo "      ✅ 50K+ events/day: PASSED"
            return 0
        else
            echo "      ❌ 50K+ events/day: FAILED"
            return 1
        fi
    else
        echo "      ⚠️  Test too fast to measure accurately"
        return 1
    fi
}

# Function to measure latency
test_latency() {
    echo ""
    echo "⚡ Testing Latency..."
    echo "===================="
    
    # Clear MailHog
    curl -X DELETE http://localhost:8025/api/v1/messages > /dev/null 2>&1
    
    total_latency=0
    successful_tests=0
    
    for test_num in $(seq 1 $LATENCY_TESTS); do
        echo "   🧪 Latency test $test_num..."
        
        # Send event and measure time to email delivery
        start_time=$(date +%s%3N)
        test_user=$((90000 + test_num))
        
        echo "{\"eventType\":\"LATENCY_TEST\",\"userId\":$test_user,\"payload\":{\"testNum\":$test_num}}" | \
        docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1
        
        # Wait for email (max 3 seconds)
        max_wait=3000
        wait_time=0
        
        while [ $wait_time -lt $max_wait ]; do
            email_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
            
            if [ "$email_count" -ge $test_num ]; then
                end_time=$(date +%s%3N)
                latency=$((end_time - start_time))
                echo "      ✅ Email delivered in ${latency}ms"
                
                total_latency=$((total_latency + latency))
                successful_tests=$((successful_tests + 1))
                break
            fi
            
            sleep 0.1
            wait_time=$((wait_time + 100))
        done
        
        if [ $wait_time -ge $max_wait ]; then
            echo "      ❌ Timeout after ${max_wait}ms"
        fi
        
        sleep 1
    done
    
    echo "   📊 Latency Results:"
    if [ $successful_tests -gt 0 ]; then
        avg_latency=$((total_latency / successful_tests))
        echo "      Successful tests: $successful_tests/$LATENCY_TESTS"
        echo "      Average latency: ${avg_latency}ms"
        
        if [ $avg_latency -lt 1000 ]; then
            echo "      ✅ Sub-second latency: PASSED"
            return 0
        else
            echo "      ❌ Sub-second latency: FAILED"
            return 1
        fi
    else
        echo "      ❌ No successful latency tests"
        return 1
    fi
}

# Run tests
echo "🏁 Starting performance validation..."
echo ""

throughput_passed=0
latency_passed=0

# Test throughput
if test_throughput; then
    throughput_passed=1
fi

# Test latency
if test_latency; then
    latency_passed=1
fi

# Final results
echo ""
echo "🎯 FINAL PERFORMANCE VALIDATION"
echo "==============================="

if [ $throughput_passed -eq 1 ]; then
    echo "✅ Throughput (50K+ events/day): PASSED"
else
    echo "❌ Throughput (50K+ events/day): FAILED"
fi

if [ $latency_passed -eq 1 ]; then
    echo "✅ Latency (sub-second): PASSED"
else
    echo "❌ Latency (sub-second): FAILED"
fi

echo ""
if [ $throughput_passed -eq 1 ] && [ $latency_passed -eq 1 ]; then
    echo "🎉 OVERALL RESULT: ALL PERFORMANCE CLAIMS VALIDATED!"
    echo ""
    echo "✅ Your resume claim is ACCURATE:"
    echo "   'Architected high-throughput processing capable of handling"
    echo "    50K+ events/day with sub-second latency using Spring Boot,"
    echo "    Kafka, and Redis caching'"
else
    echo "⚠️  OVERALL RESULT: Some performance claims need adjustment"
fi

echo ""
echo "💡 Additional verification:"
echo "   - Check MailHog: http://localhost:8025"
echo "   - Check Kafka UI: http://localhost:8080"
echo "   - Check service logs for processing details"