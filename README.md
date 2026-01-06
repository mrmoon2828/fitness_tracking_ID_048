# fitness_tracking

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Supabase Setup

Follow these steps to create the required tables, enable row-level security (RLS), and connect this app to your Supabase project.

1. Create a Supabase project
	- Go to https://app.supabase.com and create (or open) your project.

2. Create the database schema & RLS policies
	- Open the Supabase Dashboard → Database → SQL Editor.
	- Paste and run the SQL from `supabase_setup.sql` (file included in this repo). This creates the tables `workouts`, `todos`, `moods`, `water`, and `steps`, and sets owner-only RLS policies.

3. Configure authentication
	- In Supabase, enable Email sign-ups (Authentication → Settings). Optionally enable email confirmations.

4. Confirm keys and update the app (already applied in `lib/main.dart`)
	- The app uses the anon key and project URL. Verify these in `lib/main.dart`:

	- `const _supabaseUrl = 'https://sqmtgxhahwrwbtvnzpxb.supabase.co'`
	- `const _supabaseAnonKey = 'sb_publishable_44UZrUxvkDl6Fb9mcMKnAA_W0VTzNPI'`

	If you need to change keys, update those constants or store them in environment config during builds.

5. Install dependencies and run the app
	- Fetch packages:

```bash
flutter pub get
```

	- Run the app:

```bash
flutter run
```

6. Notes & best practices
	- The anon (publishable) key is intended for client use with RLS enforced. Do NOT embed Supabase service role keys in the client.
	- For production, enable email confirm, rate limits, and consider using `supabase.auth.api.resetPasswordForEmail()` flows for password recovery.
	- If you change table schemas, update the SQL in `supabase_setup.sql` and re-run it in the SQL editor.

If you want, I can also:
- Add environment/config support for keys (e.g., using `flutter_dotenv`).
- Add password-reset and email verification UX flows.

