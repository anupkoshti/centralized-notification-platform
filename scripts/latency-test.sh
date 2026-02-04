#!/bin/bash

# Latency Test - Measure end-to-end processing time
echo "⚡ Latency Test - Measuring sub-second processing"
echo "==============================================="

# Clear MailHog to start fresh
echo "🧹 Clearing MailHog..."
curl -X DELETE http://localhost:8025/api/v1/messages > /dev/null 2>&1

# Test parameters
TEST_USER_ID=88888
NUM_TESTS=5

echo "📊 Test Parameters:"
echo "   Number of tests: $NUM_TESTS"
echo "   Test user ID: $TEST_USER_ID"
echo ""

total_latency=0
successful_tests=0

for test_num in $(seq 1 $NUM_TESTS); do
    echo "🧪 Running latency test $test_num..."
    
    # Record start time (in milliseconds)
    start_time=$(date +%s%3N)
    
    # Send test event
    echo "{\"eventType\":\"LATENCY_TEST_$test_num\",\"userId\":$TEST_USER_ID,\"payload\":{\"testNumber\":$test_num,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%S.%3NZ)\"},\"source\":\"latency-test\",\"eventId\":\"latency-$test_num-$(date +%s)\"}" | \
    docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1
    
    # Wait for email to arrive (max 5 seconds)
    max_wait_ms=5000
    wait_time_ms=0
    check_interval_ms=50
    email_found=false
    
    while [ $wait_time_ms -lt $max_wait_ms ]; do
        # Check if new email arrived
        current_emails=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "
import json, sys
try:
    data = json.load(sys.stdin)
    for email in data:
        if 'LATENCY_TEST_$test_num' in email.get('Content', {}).get('Headers', {}).get('Subject', [''])[0]:
            print('FOUND')
            break
    else:
        print('NOT_FOUND')
except:
    print('ERROR')
" 2>/dev/null)
        
        if [ "$current_emails" = "FOUND" ]; then
            end_time=$(date +%s%3N)
            latency=$((end_time - start_time))
            echo "   ✅ Email delivered in ${latency}ms"
            
            total_latency=$((total_latency + latency))
            successful_tests=$((successful_tests + 1))
            email_found=true
            break
        fi
        
        # Wait before next check
        sleep 0.05
        wait_time_ms=$((wait_time_ms + check_interval_ms))
    done
    
    if [ "$email_found" = false ]; then
        echo "   ❌ Email not received within ${max_wait_ms}ms"
    fi
    
    # Small delay between tests
    sleep 1
done

echo ""
echo "🎯 Latency Test Results:"
echo "======================="
echo "   Total Tests: $NUM_TESTS"
echo "   Successful Tests: $successful_tests"

if [ $successful_tests -gt 0 ]; then
    avg_latency=$((total_latency / successful_tests))
    echo "   Average Latency: ${avg_latency}ms"
    echo "   Total Processing Time: ${total_latency}ms"
    
    echo ""
    echo "✅ Validation Results:"
    if [ $avg_latency -lt 1000 ]; then
        echo "   ✅ Sub-second latency: PASSED (${avg_latency}ms average)"
    else
        echo "   ❌ Sub-second latency: FAILED (${avg_latency}ms average)"
    fi
    
    # Performance categories
    if [ $avg_latency -lt 100 ]; then
        echo "   🚀 Performance: EXCELLENT (< 100ms)"
    elif [ $avg_latency -lt 500 ]; then
        echo "   ⚡ Performance: GOOD (< 500ms)"
    elif [ $avg_latency -lt 1000 ]; then
        echo "   ✅ Performance: ACCEPTABLE (< 1000ms)"
    else
        echo "   ⚠️  Performance: NEEDS IMPROVEMENT (> 1000ms)"
    fi
else
    echo "   ❌ No successful tests completed"
fi

echo ""
echo "💡 Check MailHog at http://localhost:8025 to see the test emails"