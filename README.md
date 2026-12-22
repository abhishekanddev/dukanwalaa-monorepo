# Dukanwalaa Monorepo

Unified monorepo for the Dukanwalaa platform (API, Web Panels, Marketing Website, and Mobile Apps).

## Repository Structure

| Path | App | Tech Stack | Deploy Target |
|---|---|---|---|
| `apps/api` | Backend REST API (`/api/v1`) | Go 1.22, Fiber v2, MongoDB, Firebase FCM, S3, Razorpay, OTPless | Vercel (Go Serverless) |
| `apps/vendor-web` | Vendor Hub (v2) | React 18, Vite 5, TypeScript, Tailwind, shadcn/ui | Vercel (Static SPA) |
| `apps/admin-web` | Admin / Vendor Panel (v1) | React 18, Vite 6, MUI | Vercel (Static SPA) |
| `apps/website` | Marketing & Legal Website | Static HTML/CSS | Vercel (Static) |
| `apps/customer-mobile` | Customer Mobile App | Flutter | Play Store / App Store |
| `apps/vendor-mobile` | Vendor Mobile App | Flutter | Play Store / App Store |
| `apps/delete-account-web` | Account Deletion Utility | Flutter Web | Vercel / Static |
| `docs` | Non-secret product & T&C docs | JSON / TXT | — |

## Deploying on Vercel (4 Projects from 1 Monorepo)

Create 4 separate projects in Vercel connected to this single Git repository, setting **Root Directory** for each:

1. **API (`apps/api`)**
   - Root Directory: `apps/api`
   - Framework Preset: `Other`
   - Required Environment Variables (see `apps/api/.env.example`):
     - `MONGO_URI` (ensure MongoDB Atlas Network Access allows `0.0.0.0/0` for Vercel serverless)
     - `JWT_SECRET_KEY`
     - `OTPLESS_ID`, `OTLESS_SEC`
     - `AWS_ACCESS_KEY`, `AWS_SECRET_KEY`, `AWS_REGION`, `AWS_BUCKET_NAME`
     - `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET`
     - `RAZORPAY_KEY_ID_TEST`, `RAZORPAY_KEY_SECRET_TEST`, `RAZORPAY_WEBHOOK_SECRET_TEST`
     - `FIREBASE_CREDENTIALS_JSON` (single-line minified Firebase service account JSON)
     - Optional: `CORS_ALLOWED_ORIGINS` (comma-separated extra origins; `*.vercel.app` and `*.dukanwalaa.com` are already allowed)
   - Custom Domain: `api.dukanwalaa.com`

2. **Vendor Panel (`apps/vendor-web`)**
   - Root Directory: `apps/vendor-web`
   - Framework Preset: `Vite` (`npm run build`, output `dist`)
   - Env Var: `VITE_API_URL=https://api.dukanwalaa.com/api/v1` (or your Vercel API URL)
   - Custom Domain: `vendor.dukanwalaa.com`

3. **Admin Panel (`apps/admin-web`)**
   - Root Directory: `apps/admin-web`
   - Framework Preset: `Vite` (`npm run build`, output `dist`)
   - Env Var: `VITE_API_URL=https://api.dukanwalaa.com/api/v1`
   - Custom Domain: `admin.dukanwalaa.com`

4. **Website (`apps/website`)**
   - Root Directory: `apps/website`
   - Framework Preset: `Other` (no build command; output `.`)
   - Custom Domain: `dukanwalaa.com`
