# سعرلي LY — Backend API

Node.js + Express + TypeScript + PostgreSQL (Prisma) backend for **سعرلي LY**.

## Setup

1. Copy `.env.example` to `.env` and configure `DATABASE_URL` and JWT secrets:
   ```bash
   cp .env.example .env
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Generate Prisma client and push/migrate schema:
   ```bash
   npm run prisma:generate
   npm run prisma:push
   ```
4. Seed sample categories, merchants, citizens, admin, and products (for testing):
   ```bash
   npm run seed
   ```
   Or prepare a clean database for production handoff (keeps only admin + core categories):
   ```bash
   npm run db:prepare-prod
   ```
5. Run in development mode:
   ```bash
   npm run dev
   ```
6. Run unit tests:
   ```bash
   npm test
   ```

## Default Seed Accounts
- **Admin:** `0910000000` / `Admin@123456`
- **Active Merchant:** `0912222221` / `Merchant@123`
- **Expired Merchant:** `0912222224` / `Merchant@123`
- **Citizen:** `0921111111` / `Citizen@123`
