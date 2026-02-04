#!/bin/bash

# Simple Load Test - Send events rapidly to test throughput
echo "🚀 Simple Load Test - Testing 50K+ events/day capability"
echo "======================================================="

# Test parameters
TOTAL_EVENTS=2000
BATCH_SIZE=100

echo "📊 Test Parameters:"
echo "   Total Events: $TOTAL_EVENTS"
echo "   Batch Size: $BATCH_SIZE"
echo ""

# Start timing
start_time=$(date +%s)
echo "⏱️  Starting load test at $(date)"

# Send events in batches
sent_count=0
for batch in $(seq 1 $((TOTAL_EVENTS / BATCH_SIZE))); do
    echo "📦 Sending batch $batch..."
    
    # Send batch of events
    for i in $(seq 1 $BATCH_SIZE); do
        user_id=$((($batch - 1) * BATCH_SIZE + i))
        
        echo "{\"eventType\":\"LOAD_TEST\",\"userId\":$user_id,\"payload\":{\"batchId\":$batch,\"eventId\":$i,\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"},\"source\":\"load-test\",\"eventId\":\"load-$user_id\"}" | \
        docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1 &
        
        sent_count=$((sent_count + 1))
    done
    
    # Wait for batch to complete
    wait
    
    echo "   ✅ Sent $sent_count events so far..."
    
    # Small delay between batches
    sleep 0.5
done

# End timing
end_time=$(date +%s)
duration=$((end_time - start_time))

echo ""
echo "🎯 Load Test Results:"
echo "===================="
echo "   Events Sent: $sent_count"
echo "   Duration: ${duration}s"

if [ $duration -gt 0 ]; then
    events_per_second=$((sent_count / duration))
    events_per_day=$((events_per_second * 86400))
    
    echo "   Events/Second: $events_per_second"
    echo "   Projected Events/Day: $events_per_day"
    
    echo ""
    echo "✅ Validation Results:"
    if [ $events_per_day -ge 50000 ]; then
        echo "   ✅ 50K+ events/day: PASSED ($events_per_day events/day)"
    else
        echo "   ❌ 50K+ events/day: FAILED ($events_per_day events/day)"
    fi
else
    echo "   ⚠️  Test completed too quickly to measure accurately"
fi

echo ""
echo "💡 Check the worker logs to see processing:"
echo "   - Email Worker: Check MailHog at http://localhost:8025"
echo "   - SMS Worker: Check SMS worker console logs"
echo "   - Push Worker: Check Push worker console logs"