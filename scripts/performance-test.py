#!/usr/bin/env python3

import json
import time
import threading
import statistics
from datetime import datetime, timedelta
from kafka import KafkaProducer, KafkaConsumer
from kafka.errors import KafkaError
import requests
import uuid
import concurrent.futures
import argparse

class PerformanceTest:
    def __init__(self, bootstrap_servers='localhost:9092'):
        self.bootstrap_servers = bootstrap_servers
        self.producer = KafkaProducer(
            bootstrap_servers=[bootstrap_servers],
            value_serializer=lambda v: json.dumps(v).encode('utf-8'),
            key_serializer=lambda k: k.encode('utf-8') if k else None,
            acks='all',
            retries=3,
            batch_size=16384,
            linger_ms=10,
            buffer_memory=33554432
        )
        self.results = {
            'sent_count': 0,
            'success_count': 0,
            'error_count': 0,
            'latencies': [],
            'start_time': None,
            'end_time': None
        }
        self.lock = threading.Lock()

    def create_test_event(self, user_id, event_type="PERFORMANCE_TEST"):
        return {
            "eventType": event_type,
            "userId": user_id,
            "payload": {
                "testId": str(uuid.uuid4()),
                "timestamp": datetime.utcnow().isoformat() + "Z",
                "message": f"Performance test event for user {user_id}"
            },
            "source": "performance-test",
            "eventId": str(uuid.uuid4()),
            "timestamp": datetime.utcnow().isoformat() + "Z"
        }

    def send_event(self, event):
        start_time = time.time()
        try:
            future = self.producer.send(
                'notification-events',
                key=str(event['userId']),
                value=event
            )
            
            # Wait for send to complete
            record_metadata = future.get(timeout=10)
            end_time = time.time()
            
            latency = (end_time - start_time) * 1000  # Convert to milliseconds
            
            with self.lock:
                self.results['success_count'] += 1
                self.results['latencies'].append(latency)
            
            return True, latency
            
        except Exception as e:
            end_time = time.time()
            latency = (end_time - start_time) * 1000
            
            with self.lock:
                self.results['error_count'] += 1
            
            print(f"Error sending event: {e}")
            return False, latency

    def run_load_test(self, total_events, concurrent_threads=10, events_per_second=None):
        """
        Run load test with specified parameters
        
        Args:
            total_events: Total number of events to send
            concurrent_threads: Number of concurrent threads
            events_per_second: Rate limiting (None for max speed)
        """
        print(f"🚀 Starting load test:")
        print(f"   Total events: {total_events:,}")
        print(f"   Concurrent threads: {concurrent_threads}")
        print(f"   Rate limit: {events_per_second or 'Unlimited'} events/sec")
        print()
        
        self.results['start_time'] = time.time()
        
        # Calculate events per thread
        events_per_thread = total_events // concurrent_threads
        remaining_events = total_events % concurrent_threads
        
        # Create thread pool
        with concurrent.futures.ThreadPoolExecutor(max_workers=concurrent_threads) as executor:
            futures = []
            
            for thread_id in range(concurrent_threads):
                thread_events = events_per_thread + (1 if thread_id < remaining_events else 0)
                future = executor.submit(self._thread_worker, thread_id, thread_events, events_per_second)
                futures.append(future)
            
            # Wait for all threads to complete
            concurrent.futures.wait(futures)
        
        self.results['end_time'] = time.time()
        self.producer.close()
        
        return self._calculate_results()

    def _thread_worker(self, thread_id, num_events, events_per_second):
        """Worker function for each thread"""
        delay = 1.0 / events_per_second if events_per_second else 0
        
        for i in range(num_events):
            user_id = (thread_id * 1000) + i + 1
            event = self.create_test_event(user_id)
            
            success, latency = self.send_event(event)
            
            with self.lock:
                self.results['sent_count'] += 1
            
            # Progress reporting
            if self.results['sent_count'] % 1000 == 0:
                print(f"📊 Sent {self.results['sent_count']:,} events...")
            
            # Rate limiting
            if delay > 0:
                time.sleep(delay)

    def _calculate_results(self):
        """Calculate and return performance metrics"""
        duration = self.results['end_time'] - self.results['start_time']
        
        metrics = {
            'total_events': self.results['sent_count'],
            'successful_events': self.results['success_count'],
            'failed_events': self.results['error_count'],
            'duration_seconds': duration,
            'events_per_second': self.results['sent_count'] / duration if duration > 0 else 0,
            'events_per_day': (self.results['sent_count'] / duration) * 86400 if duration > 0 else 0,
            'success_rate': (self.results['success_count'] / self.results['sent_count']) * 100 if self.results['sent_count'] > 0 else 0
        }
        
        if self.results['latencies']:
            metrics.update({
                'avg_latency_ms': statistics.mean(self.results['latencies']),
                'median_latency_ms': statistics.median(self.results['latencies']),
                'p95_latency_ms': self._percentile(self.results['latencies'], 95),
                'p99_latency_ms': self._percentile(self.results['latencies'], 99),
                'min_latency_ms': min(self.results['latencies']),
                'max_latency_ms': max(self.results['latencies'])
            })
        
        return metrics

    def _percentile(self, data, percentile):
        """Calculate percentile of a list"""
        sorted_data = sorted(data)
        index = int((percentile / 100) * len(sorted_data))
        return sorted_data[min(index, len(sorted_data) - 1)]

    def print_results(self, metrics):
        """Print formatted test results"""
        print("\n" + "="*60)
        print("🎯 PERFORMANCE TEST RESULTS")
        print("="*60)
        
        print(f"📊 Volume Metrics:")
        print(f"   Total Events Sent: {metrics['total_events']:,}")
        print(f"   Successful Events: {metrics['successful_events']:,}")
        print(f"   Failed Events: {metrics['failed_events']:,}")
        print(f"   Success Rate: {metrics['success_rate']:.2f}%")
        print()
        
        print(f"⚡ Throughput Metrics:")
        print(f"   Duration: {metrics['duration_seconds']:.2f} seconds")
        print(f"   Events/Second: {metrics['events_per_second']:.2f}")
        print(f"   Events/Day (Projected): {metrics['events_per_day']:,.0f}")
        print()
        
        if 'avg_latency_ms' in metrics:
            print(f"🕐 Latency Metrics:")
            print(f"   Average Latency: {metrics['avg_latency_ms']:.2f} ms")
            print(f"   Median Latency: {metrics['median_latency_ms']:.2f} ms")
            print(f"   95th Percentile: {metrics['p95_latency_ms']:.2f} ms")
            print(f"   99th Percentile: {metrics['p99_latency_ms']:.2f} ms")
            print(f"   Min Latency: {metrics['min_latency_ms']:.2f} ms")
            print(f"   Max Latency: {metrics['max_latency_ms']:.2f} ms")
            print()
        
        # Validate claims
        print(f"✅ CLAIM VALIDATION:")
        if metrics['events_per_day'] >= 50000:
            print(f"   ✅ 50K+ events/day: PASSED ({metrics['events_per_day']:,.0f} events/day)")
        else:
            print(f"   ❌ 50K+ events/day: FAILED ({metrics['events_per_day']:,.0f} events/day)")
        
        if 'avg_latency_ms' in metrics and metrics['avg_latency_ms'] < 1000:
            print(f"   ✅ Sub-second latency: PASSED ({metrics['avg_latency_ms']:.2f} ms avg)")
        elif 'avg_latency_ms' in metrics:
            print(f"   ❌ Sub-second latency: FAILED ({metrics['avg_latency_ms']:.2f} ms avg)")
        
        print("="*60)

def check_services():
    """Check if all services are running"""
    services = [
        ("Router Service", "http://localhost:8083/actuator/health"),
        ("Email Worker", "http://localhost:8081/actuator/health"),
        ("SMS Worker", "http://localhost:8087/actuator/health"),
        ("Push Worker", "http://localhost:8085/actuator/health"),
        ("Preferences Service", "http://localhost:8082/actuator/health")
    ]
    
    print("🔍 Checking service health...")
    all_healthy = True
    
    for service_name, health_url in services:
        try:
            response = requests.get(health_url, timeout=5)
            if response.status_code == 200:
                print(f"   ✅ {service_name}: Healthy")
            else:
                print(f"   ❌ {service_name}: Unhealthy (Status: {response.status_code})")
                all_healthy = False
        except Exception as e:
            print(f"   ❌ {service_name}: Unreachable ({e})")
            all_healthy = False
    
    return all_healthy

def main():
    parser = argparse.ArgumentParser(description='Performance test for notification platform')
    parser.add_argument('--events', type=int, default=10000, help='Total number of events to send')
    parser.add_argument('--threads', type=int, default=10, help='Number of concurrent threads')
    parser.add_argument('--rate', type=int, help='Events per second (optional rate limiting)')
    parser.add_argument('--skip-health', action='store_true', help='Skip health check')
    
    args = parser.parse_args()
    
    if not args.skip_health:
        if not check_services():
            print("\n❌ Some services are not healthy. Please start all services first.")
            print("Run: docker-compose up -d && ./scripts/start-all.sh")
            return
    
    print(f"\n🧪 Starting performance test with {args.events:,} events...")
    
    # Run the test
    test = PerformanceTest()
    metrics = test.run_load_test(
        total_events=args.events,
        concurrent_threads=args.threads,
        events_per_second=args.rate
    )
    
    # Print results
    test.print_results(metrics)
    
    # Save results to file
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    results_file = f"performance_results_{timestamp}.json"
    
    with open(results_file, 'w') as f:
        json.dump(metrics, f, indent=2)
    
    print(f"\n📄 Results saved to: {results_file}")

if __name__ == "__main__":
    main()