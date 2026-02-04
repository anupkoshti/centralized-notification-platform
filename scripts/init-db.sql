-- Create database if not exists
CREATE DATABASE IF NOT EXISTS notifications;

-- Create user preferences table
CREATE TABLE IF NOT EXISTS user_preferences (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    email_enabled BOOLEAN DEFAULT true,
    sms_enabled BOOLEAN DEFAULT false,
    push_enabled BOOLEAN DEFAULT true,
    quiet_hours_start VARCHAR(5),
    quiet_hours_end VARCHAR(5),
    timezone VARCHAR(50) DEFAULT 'UTC',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, event_type)
);

-- Create notification templates table
CREATE TABLE IF NOT EXISTS notification_templates (
    id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(100) NOT NULL,
    template_type VARCHAR(20) NOT NULL, -- 'subject' or 'content'
    template_content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(event_type, template_type)
);

-- Insert default templates
INSERT INTO notification_templates (event_type, template_type, template_content) VALUES
('ORDER_SHIPPED', 'subject', 'Your order {{orderId}} has been shipped'),
('ORDER_SHIPPED', 'content', 'Hi {{userName}}, great news! Your order {{orderId}} is on its way and should arrive by {{deliveryDate}}.'),
('PAYMENT_FAILED', 'subject', 'Payment failed for order {{orderId}}'),
('PAYMENT_FAILED', 'content', 'Hi {{userName}}, we couldn''t process the payment for your order {{orderId}}. Please update your payment method to complete the purchase.'),
('USER_REGISTERED', 'subject', 'Welcome to our platform!'),
('USER_REGISTERED', 'content', 'Welcome {{userName}}! Thanks for joining us. We''re excited to have you on board.'),
('PASSWORD_RESET', 'subject', 'Password reset requested'),
('PASSWORD_RESET', 'content', 'Hi {{userName}}, you requested a password reset. Click the link to reset: {{resetLink}}'),
('FRAUD_DETECTED', 'subject', 'Suspicious activity detected'),
('FRAUD_DETECTED', 'content', 'Hi {{userName}}, we detected suspicious activity on your account. Please review your recent transactions.')
ON CONFLICT (event_type, template_type) DO NOTHING;

-- Insert sample user preferences
INSERT INTO user_preferences (user_id, event_type, email_enabled, sms_enabled, push_enabled) VALUES
(1, 'ORDER_SHIPPED', true, true, true),
(1, 'PAYMENT_FAILED', true, true, false),
(1, 'USER_REGISTERED', true, false, true),
(2, 'ORDER_SHIPPED', true, false, true),
(2, 'PAYMENT_FAILED', true, true, true)
ON CONFLICT (user_id, event_type) DO NOTHING;