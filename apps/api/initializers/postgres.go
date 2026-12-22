package initializers

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"fmt"
	"os"
	"sync"
	"time"

	"github.com/dukannwalaa/customer-api/logger"
	"github.com/jackc/pgx/v5/pgxpool"
)

var (
	pgPool *pgxpool.Pool
	pgOnce sync.Once
)

// NewID generates a 24-character hex string compatible with legacy ObjectID IDs.
func NewID() string {
	b := make([]byte, 12)
	if _, err := rand.Read(b); err != nil {
		return fmt.Sprintf("%024x", time.Now().UnixNano())
	}
	return hex.EncodeToString(b)
}

func firstDatabaseURL() string {
	for _, key := range []string{
		"DATABASE_URL",
		"POSTGRES_URL",
		"POSTGRES_URL_NON_POOLING",
		"DATABASE_URL_UNPOOLED",
		"POSTGRES_PRISMA_URL",
		"NEON_DATABASE_URL",
		"NEON_POSTGRES_URL",
		"NEON_POSTGRES_URL_NON_POOLING",
		"NEON_DATABASE_URL_UNPOOLED",
		"NEON_POSTGRES_PRISMA_URL",
	} {
		if v := os.Getenv(key); v != "" {
			return v
		}
	}
	return ""
}

// InitPostgres initializes the PostgreSQL connection pool and ensures the schema exists.
func InitPostgres() *pgxpool.Pool {
	pgOnce.Do(func() {
		dbURL := firstDatabaseURL()
		if dbURL == "" {
			logger.LogError("DATABASE_URL / POSTGRES_URL environment variable is not set", nil)
			return
		}

		cfg, err := pgxpool.ParseConfig(dbURL)
		if err != nil {
			logger.LogError("Failed to parse PostgreSQL connection string", err)
			return
		}

		// Serverless-friendly connection pool settings
		cfg.MaxConns = 5
		cfg.MinConns = 0
		cfg.MaxConnLifetime = 5 * time.Minute
		cfg.MaxConnIdleTime = 1 * time.Minute

		ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()

		pool, err := pgxpool.NewWithConfig(ctx, cfg)
		if err != nil {
			logger.LogError("Failed to create PostgreSQL pool", err)
			return
		}

		if err := pool.Ping(ctx); err != nil {
			logger.LogError("Failed to ping PostgreSQL", err)
			pool.Close()
			return
		}

		if err := ensureSchema(ctx, pool); err != nil {
			logger.LogError("Failed to ensure PostgreSQL schema", err)
			pool.Close()
			return
		}

		pgPool = pool
		fmt.Println("Connected to Neon PostgreSQL and verified schema!")
	})

	return pgPool
}

// GetDB returns the initialized PostgreSQL connection pool (initializing if needed).
func GetDB() *pgxpool.Pool {
	return InitPostgres()
}

func ensureSchema(ctx context.Context, pool *pgxpool.Pool) error {
	statements := []string{
		`CREATE TABLE IF NOT EXISTS customers (
			id TEXT PRIMARY KEY,
			first_name TEXT NOT NULL DEFAULT '',
			last_name TEXT NOT NULL DEFAULT '',
			display_name TEXT NOT NULL DEFAULT '',
			mobile TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			reference TEXT NOT NULL DEFAULT '',
			status TEXT NOT NULL DEFAULT 'ACTIVE',
			order_count INT NOT NULL DEFAULT 0,
			last_order_date BIGINT NOT NULL DEFAULT 0,
			address_list JSONB NOT NULL DEFAULT '[]'::jsonb,
			vendors JSONB NOT NULL DEFAULT '[]'::jsonb,
			wish_list JSONB NOT NULL DEFAULT '[]'::jsonb,
			fcm_token TEXT NOT NULL DEFAULT '',
			fcm_tokens JSONB NOT NULL DEFAULT '[]'::jsonb,
			auth_method TEXT NOT NULL DEFAULT '',
			google_id TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0,
			deleted_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_customers_mobile ON customers (mobile)`,
		`CREATE INDEX IF NOT EXISTS idx_customers_email ON customers (email)`,

		`CREATE TABLE IF NOT EXISTS addresses (
			id TEXT PRIMARY KEY,
			customer_id TEXT NOT NULL DEFAULT '',
			line1 TEXT NOT NULL DEFAULT '',
			line2 TEXT NOT NULL DEFAULT '',
			city TEXT NOT NULL DEFAULT '',
			state TEXT NOT NULL DEFAULT '',
			country TEXT NOT NULL DEFAULT '',
			postal_code TEXT NOT NULL DEFAULT '',
			latitude DOUBLE PRECISION NOT NULL DEFAULT 0,
			longitude DOUBLE PRECISION NOT NULL DEFAULT 0,
			is_default BOOLEAN NOT NULL DEFAULT FALSE,
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_addresses_customer_id ON addresses (customer_id)`,

		`CREATE TABLE IF NOT EXISTS vendors (
			id TEXT PRIMARY KEY,
			name TEXT NOT NULL DEFAULT '',
			mobile TEXT NOT NULL DEFAULT '',
			email TEXT NOT NULL DEFAULT '',
			business_name TEXT NOT NULL DEFAULT '',
			business_logo TEXT NOT NULL DEFAULT '',
			business_mobile TEXT NOT NULL DEFAULT '',
			business_address TEXT NOT NULL DEFAULT '',
			business_pincode INT NOT NULL DEFAULT 0,
			aadhaar TEXT NOT NULL DEFAULT '',
			pan TEXT NOT NULL DEFAULT '',
			fssai TEXT NOT NULL DEFAULT '',
			gstin TEXT NOT NULL DEFAULT '',
			platform_fee DOUBLE PRECISION NOT NULL DEFAULT 0,
			delivery_charge DOUBLE PRECISION NOT NULL DEFAULT 0,
			delivery_radius DOUBLE PRECISION NOT NULL DEFAULT 0,
			free_delivery_order_amount DOUBLE PRECISION NOT NULL DEFAULT 0,
			min_order_size_amount DOUBLE PRECISION NOT NULL DEFAULT 0,
			delivery_time JSONB NOT NULL DEFAULT '{}'::jsonb,
			location JSONB NOT NULL DEFAULT '{}'::jsonb,
			reference TEXT NOT NULL DEFAULT '',
			status TEXT NOT NULL DEFAULT 'ACTIVE',
			role TEXT NOT NULL DEFAULT '',
			permissions JSONB NOT NULL DEFAULT '{}'::jsonb,
			is_store_open BOOLEAN NOT NULL DEFAULT FALSE,
			reason_for_closure TEXT NOT NULL DEFAULT '',
			closed_days JSONB NOT NULL DEFAULT '[]'::jsonb,
			order_acceptance_timings JSONB NOT NULL DEFAULT '[]'::jsonb,
			delivery_charge_config JSONB NOT NULL DEFAULT '{}'::jsonb,
			fcm_token TEXT NOT NULL DEFAULT '',
			payment_modes JSONB NOT NULL DEFAULT '[]'::jsonb,
			subscription TEXT NOT NULL DEFAULT '',
			balance_amount DOUBLE PRECISION NOT NULL DEFAULT 0,
			ad_units JSONB NOT NULL DEFAULT '{}'::jsonb,
			google_id TEXT NOT NULL DEFAULT '',
			auth_method TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_vendors_mobile ON vendors (mobile)`,
		`CREATE INDEX IF NOT EXISTS idx_vendors_email ON vendors (email)`,
		`CREATE INDEX IF NOT EXISTS idx_vendors_pincode ON vendors (business_pincode)`,
		`CREATE INDEX IF NOT EXISTS idx_vendors_role ON vendors (role)`,

		`CREATE TABLE IF NOT EXISTS categories (
			id TEXT PRIMARY KEY,
			vendor_id TEXT NOT NULL DEFAULT '',
			name TEXT NOT NULL DEFAULT '',
			image_url TEXT NOT NULL DEFAULT '',
			product_count INT NOT NULL DEFAULT 0,
			is_active BOOLEAN NOT NULL DEFAULT TRUE,
			position INT NOT NULL DEFAULT 0,
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_categories_vendor_id ON categories (vendor_id)`,

		`CREATE TABLE IF NOT EXISTS products (
			id TEXT PRIMARY KEY,
			vendor_id TEXT NOT NULL DEFAULT '',
			sku TEXT NOT NULL DEFAULT '',
			name TEXT NOT NULL DEFAULT '',
			description TEXT NOT NULL DEFAULT '',
			category_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
			price TEXT NOT NULL DEFAULT '',
			discount_price TEXT NOT NULL DEFAULT '',
			stock INT NOT NULL DEFAULT 0,
			images JSONB NOT NULL DEFAULT '[]'::jsonb,
			main_image_url TEXT NOT NULL DEFAULT '',
			is_active BOOLEAN NOT NULL DEFAULT TRUE,
			tax_rate INT NOT NULL DEFAULT 0,
			unit TEXT NOT NULL DEFAULT '',
			product_type TEXT NOT NULL DEFAULT '',
			attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_products_vendor_id ON products (vendor_id)`,
		`CREATE INDEX IF NOT EXISTS idx_products_sku ON products (sku)`,

		`CREATE TABLE IF NOT EXISTS dashboards (
			id TEXT PRIMARY KEY,
			title TEXT NOT NULL DEFAULT '',
			vendor_id TEXT NOT NULL DEFAULT '',
			products JSONB NOT NULL DEFAULT '[]'::jsonb,
			metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_dashboards_vendor_id ON dashboards (vendor_id)`,

		`CREATE TABLE IF NOT EXISTS banners (
			id TEXT PRIMARY KEY,
			vendor_id TEXT NOT NULL DEFAULT '',
			name TEXT NOT NULL DEFAULT '',
			image_url TEXT NOT NULL DEFAULT '',
			type TEXT NOT NULL DEFAULT '',
			data TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_banners_vendor_id ON banners (vendor_id)`,

		`CREATE TABLE IF NOT EXISTS orders (
			id TEXT PRIMARY KEY,
			customer_id TEXT NOT NULL DEFAULT '',
			vendor_id TEXT NOT NULL DEFAULT '',
			coupon JSONB NOT NULL DEFAULT '{}'::jsonb,
			products JSONB NOT NULL DEFAULT '[]'::jsonb,
			sub_total DOUBLE PRECISION NOT NULL DEFAULT 0,
			delivery_charge DOUBLE PRECISION NOT NULL DEFAULT 0,
			discount DOUBLE PRECISION NOT NULL DEFAULT 0,
			total_amount DOUBLE PRECISION NOT NULL DEFAULT 0,
			payment_mode TEXT NOT NULL DEFAULT '',
			razorpay_order_id TEXT NOT NULL DEFAULT '',
			order_status TEXT NOT NULL DEFAULT '',
			address TEXT NOT NULL DEFAULT '',
			name TEXT NOT NULL DEFAULT '',
			mobile TEXT NOT NULL DEFAULT '',
			expected_delivery_date BIGINT NOT NULL DEFAULT 0,
			delivery_date INT NOT NULL DEFAULT 0,
			notes TEXT NOT NULL DEFAULT '',
			platform_fee INT NOT NULL DEFAULT 0,
			reason TEXT NOT NULL DEFAULT '',
			latitude DOUBLE PRECISION NOT NULL DEFAULT 0,
			longitude DOUBLE PRECISION NOT NULL DEFAULT 0,
			order_history JSONB NOT NULL DEFAULT '[]'::jsonb,
			payment_status TEXT NOT NULL DEFAULT '',
			payment_id TEXT NOT NULL DEFAULT '',
			payment_status_message TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_orders_vendor_id ON orders (vendor_id)`,
		`CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders (customer_id)`,
		`CREATE INDEX IF NOT EXISTS idx_orders_status ON orders (order_status)`,
		`CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders (created_at DESC)`,

		`CREATE TABLE IF NOT EXISTS payments (
			id TEXT PRIMARY KEY,
			order_id TEXT NOT NULL DEFAULT '',
			customer_id TEXT NOT NULL DEFAULT '',
			vendor_id TEXT NOT NULL DEFAULT '',
			payment_status TEXT NOT NULL DEFAULT '',
			payment_method TEXT NOT NULL DEFAULT '',
			razorpay_payment_id TEXT NOT NULL DEFAULT '',
			razorpay_order_id TEXT NOT NULL DEFAULT '',
			amount DOUBLE PRECISION NOT NULL DEFAULT 0,
			currency TEXT NOT NULL DEFAULT '',
			receipt TEXT NOT NULL DEFAULT '',
			payment_capture_status TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_payments_razorpay_order_id ON payments (razorpay_order_id)`,

		`CREATE TABLE IF NOT EXISTS webhooks (
			id TEXT PRIMARY KEY,
			event_type TEXT NOT NULL DEFAULT '',
			payload TEXT NOT NULL DEFAULT '',
			razorpay_order_id TEXT NOT NULL DEFAULT '',
			processed_status TEXT NOT NULL DEFAULT '',
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_webhooks_razorpay_order_id ON webhooks (razorpay_order_id)`,

		`CREATE TABLE IF NOT EXISTS coupons (
			id TEXT PRIMARY KEY,
			vendor_id TEXT NOT NULL DEFAULT '',
			code TEXT NOT NULL DEFAULT '',
			description TEXT NOT NULL DEFAULT '',
			discount_type TEXT NOT NULL DEFAULT '',
			discount_value DOUBLE PRECISION NOT NULL DEFAULT 0,
			max_discount DOUBLE PRECISION NOT NULL DEFAULT 0,
			min_cart_value DOUBLE PRECISION NOT NULL DEFAULT 0,
			user_eligibility TEXT NOT NULL DEFAULT '',
			eligible_users JSONB NOT NULL DEFAULT '[]'::jsonb,
			valid_from DOUBLE PRECISION NOT NULL DEFAULT 0,
			valid_till DOUBLE PRECISION NOT NULL DEFAULT 0,
			usage_limit INT NOT NULL DEFAULT 0,
			user_usage_limit INT NOT NULL DEFAULT 0,
			reward_product_id TEXT NOT NULL DEFAULT '',
			reward_product_name TEXT NOT NULL DEFAULT '',
			reward_product_image TEXT NOT NULL DEFAULT '',
			reward_trigger_value DOUBLE PRECISION NOT NULL DEFAULT 0,
			is_active BOOLEAN NOT NULL DEFAULT TRUE,
			created_at BIGINT NOT NULL DEFAULT 0,
			updated_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_coupons_vendor_id ON coupons (vendor_id)`,
		`CREATE INDEX IF NOT EXISTS idx_coupons_code ON coupons (code)`,

		`CREATE TABLE IF NOT EXISTS coupon_usages (
			id TEXT PRIMARY KEY,
			coupon_id TEXT NOT NULL DEFAULT '',
			user_id TEXT NOT NULL DEFAULT '',
			used_at BIGINT NOT NULL DEFAULT 0
		)`,
		`CREATE INDEX IF NOT EXISTS idx_coupon_usages_coupon_user ON coupon_usages (coupon_id, user_id)`,
	}

	for _, stmt := range statements {
		if _, err := pool.Exec(ctx, stmt); err != nil {
			return fmt.Errorf("schema error: %w", err)
		}
	}
	return nil
}
