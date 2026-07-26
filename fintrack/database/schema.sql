-- ============================================
-- FinTrack Egypt - Database Migration
-- Supabase PostgreSQL
-- ============================================

-- ============================================
-- 1. Enum Types
-- ============================================

CREATE TYPE app_role AS ENUM (
    'super_admin', 
    'manager', 
    'accountant', 
    'user', 
    'viewer'
);

CREATE TYPE device_type AS ENUM ('android', 'ios');

CREATE TYPE account_type AS ENUM ('bank', 'ewallet', 'card');

CREATE TYPE transaction_type AS ENUM ('credit', 'debit', 'transfer');

CREATE TYPE source_type AS ENUM ('notification', 'sms', 'manual', 'import');

CREATE TYPE transaction_status AS ENUM ('pending', 'confirmed', 'rejected');

CREATE TYPE access_level AS ENUM ('read', 'full');

-- ============================================
-- 2. Profiles Table
-- ============================================

CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    phone TEXT,
    avatar_url TEXT,
    role app_role NOT NULL DEFAULT 'user',
    manager_code TEXT UNIQUE,
    parent_manager_id UUID REFERENCES profiles(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index for manager lookups
CREATE INDEX idx_profiles_role ON profiles(role);
CREATE INDEX idx_profiles_manager_code ON profiles(manager_code);
CREATE INDEX idx_profiles_parent_manager ON profiles(parent_manager_id);

-- ============================================
-- 3. Devices Table
-- ============================================

CREATE TABLE devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    device_name TEXT NOT NULL,
    device_type device_type NOT NULL,
    device_uid TEXT,
    fcm_token TEXT,
    is_active BOOLEAN DEFAULT true,
    last_sync_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_devices_user ON devices(user_id);
CREATE INDEX idx_devices_active ON devices(is_active);

-- ============================================
-- 4. Accounts Table (Bank + E-Wallet)
-- ============================================

CREATE TABLE accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    account_type account_type NOT NULL,
    provider_id TEXT NOT NULL,
    account_name TEXT NOT NULL,
    account_number TEXT,
    current_balance DECIMAL(15,2) DEFAULT 0,
    currency TEXT DEFAULT 'EGP',
    color TEXT DEFAULT '#2196F3',
    icon TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_accounts_user ON accounts(user_id);
CREATE INDEX idx_accounts_provider ON accounts(provider_id);

-- ============================================
-- 5. Categories Table
-- ============================================

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar TEXT NOT NULL,
    name_en TEXT NOT NULL,
    icon TEXT,
    color TEXT DEFAULT '#607D8B',
    parent_id UUID REFERENCES categories(id),
    type transaction_type,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Default Categories
INSERT INTO categories (name_ar, name_en, icon, color, type, sort_order) VALUES
('طعام وشراب', 'Food & Drinks', 'restaurant', '#FF5722', 'debit', 1),
('مواصلات', 'Transportation', 'directions_car', '#FF9800', 'debit', 2),
('تسوق', 'Shopping', 'shopping_bag', '#E91E63', 'debit', 3),
('فواتير', 'Bills', 'receipt_long', '#9C27B0', 'debit', 4),
('ترفيه', 'Entertainment', 'movie', '#3F51B5', 'debit', 5),
('صحة', 'Health', 'medical_services', '#009688', 'debit', 6),
('تعليم', 'Education', 'school', '#2196F3', 'debit', 7),
('راتب', 'Salary', 'payments', '#4CAF50', 'credit', 8),
('تحويل وارد', 'Incoming Transfer', 'call_received', '#8BC34A', 'credit', 9),
('تحويل صادر', 'Outgoing Transfer', 'call_made', '#F44336', 'debit', 10),
('استثمار', 'Investment', 'trending_up', '#673AB7', null, 11),
('أخرى', 'Other', 'more_horiz', '#607D8B', null, 12);

-- ============================================
-- 6. Transactions Table
-- ============================================

CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    account_id UUID REFERENCES accounts(id) ON DELETE SET NULL,
    device_id UUID REFERENCES devices(id),
    
    type transaction_type NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    currency TEXT DEFAULT 'EGP',
    description TEXT,
    reference_number TEXT,
    
    source source_type NOT NULL,
    raw_message TEXT,
    provider_id TEXT,
    
    category_id UUID REFERENCES categories(id),
    tags TEXT[],
    
    transaction_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    status transaction_status DEFAULT 'pending',
    is_duplicate BOOLEAN DEFAULT false,
    
    CONSTRAINT positive_amount CHECK (amount > 0)
);

CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_account ON transactions(account_id);
CREATE INDEX idx_transactions_date ON transactions(transaction_date DESC);
CREATE INDEX idx_transactions_type ON transactions(type);
CREATE INDEX idx_transactions_status ON transactions(status);
CREATE INDEX idx_transactions_reference ON transactions(reference_number);
CREATE INDEX idx_transactions_source ON transactions(source);

-- Full text search on description
CREATE INDEX idx_transactions_description ON transactions USING GIN (to_tsvector('simple', coalesce(description, '')));

-- ============================================
-- 7. Parser Rules Table
-- ============================================

CREATE TABLE parser_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id TEXT NOT NULL,
    provider_name_ar TEXT NOT NULL,
    source_type source_type NOT NULL,
    sender_pattern TEXT,
    pattern TEXT NOT NULL,
    field_mapping JSONB NOT NULL,
    sample_message TEXT,
    priority INT DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_parser_rules_provider ON parser_rules(provider_id);
CREATE INDEX idx_parser_rules_source ON parser_rules(source_type);

-- ============================================
-- 8. Manager Device Access Table
-- ============================================

CREATE TABLE manager_device_access (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    manager_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    access_level access_level DEFAULT 'read',
    granted_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ,
    UNIQUE(manager_id, device_id)
);

CREATE INDEX idx_manager_access_manager ON manager_device_access(manager_id);
CREATE INDEX idx_manager_access_device ON manager_device_access(device_id);
CREATE INDEX idx_manager_access_user ON manager_device_access(user_id);

-- ============================================
-- 9. Audit Logs Table
-- ============================================

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES profiles(id),
    action TEXT NOT NULL,
    resource_type TEXT,
    resource_id UUID,
    details JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);

-- ============================================
-- 10. Default Parser Rules
-- ============================================

INSERT INTO parser_rules (provider_id, provider_name_ar, source_type, sender_pattern, pattern, field_mapping, sample_message, priority) VALUES

-- Vodafone Cash
('vodafone_cash', 'فودافون كاش', 'sms', 'Vodafone Cash',
 'تم\s+(?<action>استلام|تحويل|ارسال|سداد|شحن|دفع|تحويل\s+بنكي)\s+(?<amount>[\d,]+\.?\d*)\s*ج\.?م?\s*(?:من|إلى|لـ?)?\s*(?<counterparty>\d+)?\s*(?:\.?\s*الرصيد الحالي:?\s*(?<balance>[\d,]+\.?\d*))?',
 '{"action": "type_map", "amount": "amount", "counterparty": "counterparty", "balance": "balance"}'::jsonb,
 'تم استلام 500.00 ج.م من 01012345678. الرصيد الحالي: 1,250.00 ج.م',
 1),

-- InstaPay
('instapay', 'إنستاباي', 'sms', 'InstaPay',
 '(?<action>تم\s+تحويل|تم\s+استلام)\s+(?<amount>[\d,]+\.?\d*)\s*(?:EGP|ج\.?م?)\s*(?:إلى|من)\s*(?:حساب\s*)?(?<counterparty>[\w\s]+)',
 '{"action": "type_map", "amount": "amount", "counterparty": "counterparty"}'::jsonb,
 'تم تحويل 1,000.00 EGP إلى حساب Ahmed Mohamed بنجاح',
 1),

-- CIB
('cib', 'البنك التجاري الدولي', 'sms', 'CIB',
 'تم\s+(?<action>خصم|إضافة|ايداع|تحويل)\s+(?<amount>[\d,]+\.?\d*)\s*(?:EGP|ج\.?م?)\s*(?:من|إلى)?\s*(?:حسابكم\s*)?(?:\*{4})?(?<account>\d{4})?\s*(?:\.?\s*الرصيد المتبقي:?\s*(?<balance>[\d,]+\.?\d*))?',
 '{"action": "type_map", "amount": "amount", "account": "account", "balance": "balance"}'::jsonb,
 'تم خصم 2,500.00 EGP من حسابكم ****1234. الرصيد المتبقي: 15,000.00 EGP',
 1),

-- Fawry
('fawry', 'فوري', 'sms', 'Fawry',
 '(?:تم\s+)?(?:الدفع|الشحن|التحويل)\s*(?:بنجاح)?\s*(?:عبر\s+)?فوري\s*(?:\.?\s*المبلغ:?\s*)?(?<amount>[\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)',
 '{"action": "type_map", "amount": "amount"}'::jsonb,
 'تم الدفع بنجاح عبر فوري. المبلغ: 350.00 ج.م. رقم العملية: FR1234567890',
 1),

-- Etisalat Cash
('etisalat_cash', 'اتصالات كاش', 'sms', 'Etisalat Cash',
 'تم\s+(?<action>استلام|تحويل|ارسال|سداد|شحن)\s+(?<amount>[\d,]+\.?\d*)\s*ج\.?م?\s*(?:من|إلى)?\s*(?<counterparty>\d+)?\s*(?:\.?\s*رصيدك:?\s*(?<balance>[\d,]+\.?\d*))?',
 '{"action": "type_map", "amount": "amount", "counterparty": "counterparty", "balance": "balance"}'::jsonb,
 'تم استلام 200.00 ج.م من 01112345678. رصيدك: 800.00 ج.م',
 1),

-- NBE (National Bank of Egypt)
('nbe', 'البنك الأهلي المصري', 'sms', 'NBE',
 'تم\s+(?<action>خصم|إضافة|تحويل)\s+(?<amount>[\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*(?:من|إلى)?\s*(?:حساب\s*)?(?:\*{4})?(?<account>\d{4})?',
 '{"action": "type_map", "amount": "amount", "account": "account"}'::jsonb,
 'تم خصم 1,500.00 ج.م من حساب ****5678',
 1);

-- ============================================
-- 11. Functions & Triggers
-- ============================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_profiles_updated_at 
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_accounts_updated_at 
    BEFORE UPDATE ON accounts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at 
    BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Generate manager code
CREATE OR REPLACE FUNCTION generate_manager_code()
RETURNS TEXT AS $$
BEGIN
    RETURN 'MGR-' || upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6));
END;
$$ language 'plpgsql';

-- Create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, role)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
        COALESCE((NEW.raw_user_meta_data->>'role')::app_role, 'user')
    );
    RETURN NEW;
END;
$$ language 'plpgsql' SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Update account balance on new transaction
CREATE OR REPLACE FUNCTION update_account_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.account_id IS NOT NULL THEN
        IF NEW.type = 'credit' THEN
            UPDATE accounts 
            SET current_balance = current_balance + NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.account_id;
        ELSIF NEW.type = 'debit' THEN
            UPDATE accounts 
            SET current_balance = current_balance - NEW.amount,
                updated_at = NOW()
            WHERE id = NEW.account_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER on_transaction_created
    AFTER INSERT ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_account_balance();

-- ============================================
-- 12. Row Level Security
-- ============================================

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE devices ENABLE ROW LEVEL SECURITY;
ALTER TABLE accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE parser_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE manager_device_access ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- ============================================
-- Profiles Policies
-- ============================================

CREATE POLICY "Public profiles are viewable by everyone"
ON profiles FOR SELECT
USING (true);

CREATE POLICY "Users can update own profile"
ON profiles FOR UPDATE
USING (auth.uid() = id);

-- ============================================
-- Devices Policies
-- ============================================

CREATE POLICY "Users can view own devices"
ON devices FOR SELECT
USING (
    auth.uid() = user_id 
    OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE id = auth.uid() AND role IN ('manager', 'super_admin')
    )
    OR EXISTS (
        SELECT 1 FROM manager_device_access
        WHERE manager_id = auth.uid() AND device_id = devices.id
    )
);

CREATE POLICY "Users can create own devices"
ON devices FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own devices"
ON devices FOR UPDATE
USING (auth.uid() = user_id);

-- ============================================
-- Accounts Policies
-- ============================================

CREATE POLICY "Users can view own accounts"
ON accounts FOR SELECT
USING (
    auth.uid() = user_id 
    OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE id = auth.uid() AND role IN ('manager', 'super_admin')
    )
    OR EXISTS (
        SELECT 1 FROM manager_device_access mda
        JOIN devices d ON d.id = mda.device_id
        WHERE mda.manager_id = auth.uid() AND d.user_id = accounts.user_id
    )
);

CREATE POLICY "Users can manage own accounts"
ON accounts FOR ALL
USING (auth.uid() = user_id);

-- ============================================
-- Transactions Policies
-- ============================================

CREATE POLICY "Users can view own transactions"
ON transactions FOR SELECT
USING (
    auth.uid() = user_id 
    OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE id = auth.uid() AND role IN ('manager', 'super_admin')
    )
    OR EXISTS (
        SELECT 1 FROM manager_device_access mda
        JOIN devices d ON d.id = mda.device_id
        WHERE mda.manager_id = auth.uid() AND d.user_id = transactions.user_id
    )
);

CREATE POLICY "Users can create own transactions"
ON transactions FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own transactions"
ON transactions FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own transactions"
ON transactions FOR DELETE
USING (auth.uid() = user_id);

-- ============================================
-- Categories Policies (Read-only for all)
-- ============================================

CREATE POLICY "Categories are viewable by everyone"
ON categories FOR SELECT
USING (true);

-- ============================================
-- Parser Rules Policies (Read-only for all)
-- ============================================

CREATE POLICY "Parser rules are viewable by all authenticated users"
ON parser_rules FOR SELECT
USING (auth.role() = 'authenticated');

-- ============================================
-- Manager Device Access Policies
-- ============================================

CREATE POLICY "Managers can view their access grants"
ON manager_device_access FOR SELECT
USING (
    manager_id = auth.uid() 
    OR user_id = auth.uid()
    OR EXISTS (
        SELECT 1 FROM profiles 
        WHERE id = auth.uid() AND role = 'super_admin'
    )
);

CREATE POLICY "Users can grant access to managers"
ON manager_device_access FOR INSERT
WITH CHECK (user_id = auth.uid() OR EXISTS (
    SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('manager', 'super_admin')
));

CREATE POLICY "Access can be revoked"
ON manager_device_access FOR DELETE
USING (
    user_id = auth.uid() 
    OR manager_id = auth.uid()
    OR EXISTS (
        SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'super_admin'
    )
);

-- ============================================
-- 13. Helper Views
-- ============================================

-- Dashboard summary view
CREATE OR REPLACE VIEW v_dashboard_summary AS
SELECT 
    p.id as user_id,
    p.full_name,
    p.role,
    COUNT(DISTINCT a.id) as total_accounts,
    COUNT(DISTINCT d.id) as total_devices,
    COALESCE(SUM(a.current_balance), 0) as total_balance,
    COUNT(t.id) as total_transactions,
    COUNT(t.id) FILTER (WHERE t.type = 'credit') as credit_count,
    COUNT(t.id) FILTER (WHERE t.type = 'debit') as debit_count,
    COALESCE(SUM(t.amount) FILTER (WHERE t.type = 'credit'), 0) as total_credits,
    COALESCE(SUM(t.amount) FILTER (WHERE t.type = 'debit'), 0) as total_debits
FROM profiles p
LEFT JOIN accounts a ON a.user_id = p.id AND a.is_active = true
LEFT JOIN devices d ON d.user_id = p.id AND d.is_active = true
LEFT JOIN transactions t ON t.user_id = p.id 
    AND t.transaction_date >= date_trunc('month', CURRENT_DATE)
GROUP BY p.id, p.full_name, p.role;

-- Manager overview
CREATE OR REPLACE VIEW v_manager_overview AS
SELECT 
    m.id as manager_id,
    m.full_name as manager_name,
    COUNT(DISTINCT mda.user_id) as managed_users,
    COUNT(DISTINCT mda.device_id) as managed_devices,
    COALESCE(SUM(a.current_balance), 0) as total_managed_balance
FROM profiles m
LEFT JOIN manager_device_access mda ON mda.manager_id = m.id
LEFT JOIN accounts a ON a.user_id = mda.user_id AND a.is_active = true
WHERE m.role IN ('manager', 'super_admin')
GROUP BY m.id, m.full_name;

-- ============================================
-- 14. Storage Buckets
-- ============================================

-- Note: Create these via Supabase Dashboard or API
-- Bucket: avatars (public, 2MB max)
-- Bucket: receipts (private, 10MB max)
-- Bucket: exports (private, 50MB max)
