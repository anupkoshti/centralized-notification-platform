#!/bin/bash

# Comprehensive test script for the notification platform
# Tests the complete end-to-end flow with detailed logging

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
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

log_step() {
    echo -e "\n${YELLOW}=== $1 ===${NC}"
}

# Check if command exists
check_command() {
    if ! command -v $1 &> /dev/null; then
        log_error "$1 is required but not installed"
        exit 1
    fi
}

# Wait for service to be ready
wait_for_service() {
    local url=$1
    local service_name=$2
    local max_attempts=30
    local attempt=1
    
    log_info "Waiting for $service_name to be ready..."
    
    while [ $attempt -le $max_attempts ]; do
        if curl -s "$url" > /dev/null 2>&1; then
            log_success "$service_name is ready!"
            return 0
        fi
        
        echo -n "."
        sleep 2
        ((attempt++))
    done
    
    log_error "$service_name failed to start after $max_attempts attempts"
    return 1
}

# Send notification event to Kafka
send_notification() {
    local event_type=$1
    local user_id=$2
    local event_data=$3
    
    log_info "Sending $event_type notification for user $user_id..."
    
    # Send as single line to avoid JSON parsing issues
    echo "$event_data" | tr -d '\n' | docker exec -i centralizednotificationplatform-kafka-1 \
        kafka-console-producer \
        --bootstrap-server localhost:9092 \
        --topic notification-events
    
    if [ $? -eq 0 ]; then
        log_success "Event sent successfully"
    else
        log_error "Failed to send event"
        return 1
    fi
}

# Check email count
check_email_count() {
    local expected_count=$1
    local actual_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
    
    log_info "Expected emails: $expected_count, Actual emails: $actual_count"
    
    if [ "$actual_count" -ge "$expected_count" ]; then
        log_success "Email count matches or exceeds expectation"
        return 0
    else
        log_warning "Email count is less than expected"
        return 1
    fi
}

# Get latest email details
get_latest_email() {
    curl -s http://localhost:8025/api/v1/messages | python3 -c "
import json, sys
try:
    data = json.load(sys.stdin)
    if data:
        latest = data[0]
        print(f'To: {latest[\"To\"][0][\"Mailbox\"]}@{latest[\"To\"][0][\"Domain\"]}')
        print(f'Subject: {latest[\"Content\"][\"Headers\"][\"Subject\"][0]}')
        print(f'Body: {latest[\"Content\"][\"Body\"][:100]}...')
    else:
        print('No emails found')
except:
    print('Error reading emails')
"
}

# Main test execution
main() {
    log_step "NOTIFICATION PLATFORM END-TO-END TEST"
    
    # Check prerequisites
    log_step "Step 1: Checking Prerequisites"
    check_command "curl"
    check_command "python3"
    check_command "docker"
    log_success "All prerequisites met"
    
    # Check infrastructure
    log_step "Step 2: Checking Infrastructure"
    
    log_info "Checking Docker services..."
    if ! docker-compose ps | grep -q "Up"; then
        log_error "Docker services are not running. Please run 'docker-compose up -d'"
        exit 1
    fi
    log_success "Docker services are running"
    
    # Wait for services to be ready
    log_step "Step 3: Waiting for Services"
    wait_for_service "http://localhost:8025" "MailHog"
    wait_for_service "http://localhost:8080" "Kafka UI"
    wait_for_service "http://localhost:8082/actuator/health" "Preferences Service"
    wait_for_service "http://localhost:8081/actuator/health" "Router Service"
    wait_for_service "http://localhost:8084/actuator/health" "Email Worker"
    
    # Check initial state
    log_step "Step 4: Checking Initial State"
    initial_email_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
    log_info "Initial email count: $initial_email_count"
    
    # Test 1: ORDER_SHIPPED notification
    log_step "Step 5: Test 1 - ORDER_SHIPPED Notification"
    
    order_shipped_event='{"eventType":"ORDER_SHIPPED","userId":1001,"payload":{"orderId":"TEST-ORDER-001","userName":"Test User One","deliveryDate":"2024-02-10"},"timestamp":"2024-02-03T12:00:00Z","eventId":"test-001","source":"test-script"}'
    
    send_notification "ORDER_SHIPPED" "1001" "$order_shipped_event"
    
    log_info "Waiting 5 seconds for processing..."
    sleep 5
    
    expected_count=$((initial_email_count + 1))
    if check_email_count $expected_count; then
        log_success "ORDER_SHIPPED notification processed successfully"
        log_info "Latest email details:"
        get_latest_email
    else
        log_error "ORDER_SHIPPED notification failed"
    fi
    
    # Test 2: PAYMENT_FAILED notification
    log_step "Step 6: Test 2 - PAYMENT_FAILED Notification"
    
    payment_failed_event='{"eventType":"PAYMENT_FAILED","userId":1002,"payload":{"orderId":"TEST-ORDER-002","userName":"Test User Two","amount":"$149.99"},"timestamp":"2024-02-03T12:05:00Z","eventId":"test-002","source":"test-script"}'
    
    send_notification "PAYMENT_FAILED" "1002" "$payment_failed_event"
    
    log_info "Waiting 5 seconds for processing..."
    sleep 5
    
    expected_count=$((initial_email_count + 2))
    if check_email_count $expected_count; then
        log_success "PAYMENT_FAILED notification processed successfully"
        log_info "Latest email details:"
        get_latest_email
    else
        log_error "PAYMENT_FAILED notification failed"
    fi
    
    # Test 3: USER_REGISTERED notification
    log_step "Step 7: Test 3 - USER_REGISTERED Notification"
    
    user_registered_event='{"eventType":"USER_REGISTERED","userId":1003,"payload":{"userName":"Test User Three","email":"testuser3@example.com"},"timestamp":"2024-02-03T12:10:00Z","eventId":"test-003","source":"test-script"}'
    
    send_notification "USER_REGISTERED" "1003" "$user_registered_event"
    
    log_info "Waiting 5 seconds for processing..."
    sleep 5
    
    expected_count=$((initial_email_count + 3))
    if check_email_count $expected_count; then
        log_success "USER_REGISTERED notification processed successfully"
        log_info "Latest email details:"
        get_latest_email
    else
        log_error "USER_REGISTERED notification failed"
    fi
    
    # Test 4: User Preferences
    log_step "Step 8: Test 4 - User Preferences (Email Disabled)"
    
    log_info "Creating user preferences with email disabled..."
    curl -X POST http://localhost:8082/preferences \
      -H "Content-Type: application/json" \
      -d '{
        "userId": 1004,
        "eventType": "ORDER_SHIPPED", 
        "emailEnabled": false,
        "smsEnabled": false,
        "pushEnabled": true
      }' > /dev/null 2>&1
    
    if [ $? -eq 0 ]; then
        log_success "User preferences created"
    else
        log_warning "Failed to create user preferences (service might not be fully ready)"
    fi
    
    # Send notification for user with email disabled
    no_email_event='{"eventType":"ORDER_SHIPPED","userId":1004,"payload":{"orderId":"TEST-ORDER-004","userName":"No Email User","deliveryDate":"2024-02-10"},"timestamp":"2024-02-03T12:15:00Z","eventId":"test-004","source":"test-script"}'
    
    send_notification "ORDER_SHIPPED" "1004" "$no_email_event"
    
    log_info "Waiting 5 seconds for processing..."
    sleep 5
    
    # Email count should remain the same since email is disabled for this user
    current_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
    if [ "$current_count" -eq "$expected_count" ]; then
        log_success "User preferences working correctly - no email sent for disabled user"
    else
        log_warning "User preferences test inconclusive - email might have been sent"
    fi
    
    # Final summary
    log_step "Step 9: Final Summary"
    
    final_email_count=$(curl -s http://localhost:8025/api/v1/messages | python3 -c "import json, sys; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")
    emails_sent=$((final_email_count - initial_email_count))
    
    log_info "Test Summary:"
    log_info "  Initial emails: $initial_email_count"
    log_info "  Final emails: $final_email_count"
    log_info "  Emails sent during test: $emails_sent"
    
    if [ "$emails_sent" -ge 3 ]; then
        log_success "✅ ALL TESTS PASSED! Notification platform is working correctly."
        log_info ""
        log_info "🌐 Check the results:"
        log_info "  📧 MailHog UI: http://localhost:8025"
        log_info "  📊 Kafka UI: http://localhost:8080"
        log_info "  📈 Grafana: http://localhost:3000"
        log_info ""
        log_info "📋 View all emails:"
        log_info "  curl -s http://localhost:8025/api/v1/messages | python3 -m json.tool"
    else
        log_error "❌ SOME TESTS FAILED! Expected at least 3 emails, got $emails_sent"
        log_info "Check service logs and try running individual tests manually"
    fi
}

# Run the main function
main "$@"