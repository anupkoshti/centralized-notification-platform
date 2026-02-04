#!/bin/bash

# Quick Performance Test Script
# Tests the claim: "50K+ events/day with sub-second latency"

set -e

echo "🚀 Quick Performance Test for Notification Platform"
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Python dependencies are installed
check_dependencies() {
    log_info "Checking dependencies..."
    
    if ! command -v python3 &> /dev/null; then
        log_error "Python3 is required but not installed"
        exit 1
    fi
    
    # Check if kafka-python is installed
    if ! python3 -c "import kafka" 2>/dev/null; then
        log_warning "kafka-python not found. Installing..."
        pip3 install kafka-python requests
    fi
    
    log_success "Dependencies OK"
}

# Quick burst test - send events as fast as possible
quick_burst_test() {
    local num_events=$1
    log_info "Running quick burst test with $num_events events..."
    
    start_time=$(date +%s.%N)
    
    for i in $(seq 1 $num_events); do
        echo "{\"eventType\":\"BURST_TEST\",\"userId\":$i,\"payload\":{\"testId\":\"burst-$i\",\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"},\"source\":\"quick-test\",\"eventId\":\"evt-$i\"}" | \
        docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1
        
        # Progress indicator
        if [ $((i % 100)) -eq 0 ]; then
            echo -n "."
        fi
    done
    
    end_time=$(date +%s.%N)
    duration=$(echo "$end_time - $start_time" | bc)
    events_per_second=$(echo "scale=2; $num_events / $duration" | bc)
    events_per_day=$(echo "scale=0; $events_per_second * 86400" | bc)
    
    echo ""
    log_success "Burst test completed!"
    echo "   Events sent: $num_events"
    echo "   Duration: ${duration}s"
    echo "   Events/second: $events_per_second"
    echo "   Projected events/day: $events_per_day"
    
    # Validate 50K+ events/day claim
    if (( $(echo "$events_per_day >= 50000" | bc -l) )); then
        log_success "✅ 50K+ events/day: PASSED ($events_per_day events/day)"
    else
        log_warning "❌ 50K+ events/day: FAILED ($events_per_day events/day)"
    fi
}

# Test latency by measuring end-to-end processing time
test_latency() {
    log_info "Testing end-to-end latency..."
    
    # Clear MailHog to get clean measurements
    curl -X DELETE http://localhost:8025/api/v1/messages > /dev/null 2>&1 || true
    
    # Send a test event and measure time to email delivery
    start_time=$(date +%s.%N)
    test_user_id=99999
    
    echo "{\"eventType\":\"LATENCY_TEST\",\"userId\":$test_user_id,\"payload\":{\"testId\":\"latency-test\",\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"},\"source\":\"latency-test\",\"eventId\":\"latency-evt\"}" | \
    docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events > /dev/null 2>&1
    
    # Wait for email to arrive and measure latency
    max_wait=10
    wait_time=0
    email_received=false
    
    while [ $wait_time -lt $max_wait ]; do
        sleep 0.1
        wait_time=$(echo "$wait_time + 0.1" | bc)
        
        # Check if email arrived
        email_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
        
        if [ "$email_count" -gt 0 ]; then
            end_time=$(date +%s.%N)
            latency=$(echo "($end_time - $start_time) * 1000" | bc)
            email_received=true
            break
        fi
    done
    
    if [ "$email_received" = true ]; then
        log_success "✅ Email delivered in ${latency}ms"
        
        if (( $(echo "$latency < 1000" | bc -l) )); then
            log_success "✅ Sub-second latency: PASSED (${latency}ms)"
        else
            log_warning "❌ Sub-second latency: FAILED (${latency}ms)"
        fi
    else
        log_error "❌ Email not received within ${max_wait}s"
    fi
}

# Monitor system resources during test
monitor_resources() {
    log_info "Monitoring system resources..."
    
    # Get Docker container stats
    echo "📊 Container Resource Usage:"
    docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}" | grep -E "(kafka|postgres|redis|notification)" || true
    
    # Check Kafka topics
    echo ""
    echo "📈 Kafka Topic Status:"
    docker exec centralizednotificationplatform-kafka-1 kafka-topics --bootstrap-server localhost:9092 --list | grep -E "(notification|email|sms|push)" || true
}

# Main test execution
main() {
    echo "Starting performance validation..."
    echo ""
    
    # Check dependencies
    check_dependencies
    
    # Check if bc is available for calculations
    if ! command -v bc &> /dev/null; then
        log_error "bc (calculator) is required but not installed"
        log_info "Install with: brew install bc (macOS) or apt-get install bc (Ubuntu)"
        exit 1
    fi
    
    # Monitor initial state
    monitor_resources
    echo ""
    
    # Run quick burst test (1000 events)
    quick_burst_test 1000
    echo ""
    
    # Test latency
    test_latency
    echo ""
    
    # Final resource check
    log_info "Final resource check..."
    monitor_resources
    
    echo ""
    echo "🎯 Performance Test Summary:"
    echo "================================"
    echo "✅ Throughput test completed"
    echo "✅ Latency test completed"
    echo "✅ Resource monitoring completed"
    echo ""
    echo "💡 For more comprehensive testing, run:"
    echo "   python3 scripts/performance-test.py --events 10000 --threads 10"
}

# Run main function
main "$@"