# Study Abroad Companion Backend

## Run

1. Copy `.env.example` to `.env` and set values.
2. Install dependencies:
   - `npm install`
3. Start development server:
   - `npm run dev`

Default base URL: `http://localhost:4000`

## Auth Endpoints

- `POST /auth/register`
  - body: `{ "name": "...", "email": "...", "password": "...", "photo_url": "..." }`
- `POST /auth/login`
  - body: `{ "email": "...", "password": "..." }`
- `GET /auth/me` (protected)
  - header: `Authorization: Bearer <jwt_token>`
- `POST /ai/chat` (protected)
  - header: `Authorization: Bearer <jwt_token>`
  - body: `{ "message": "Budget 100 juta cocok ke mana?", "history": [] }`
  - requires `OPENAI_API_KEY` in `backend/.env`

## Response Shape

```json
{
  "success": true,
  "message": "Login success",
  "data": {
    "token": "jwt_token_here",
    "user": {
      "id_user": 1,
      "name": "User",
      "email": "user@mail.com",
      "photo_url": null
    }
  }
}
```
