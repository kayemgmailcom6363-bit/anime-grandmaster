# Anime Grandmaster — GC Championship

A responsive, single-page anime quiz for GitHub Pages. Visual direction: dark plum + espresso brown, antique gold, parchment-like warmth, and a cool neon-blue accent.

## What's included
- 20 questions that progressively move from popular anime to deep-cut titles.
- 5 points per correct answer (100 maximum).
- GC username entry.
- Server-side score calculation and one-attempt-per-username enforcement.
- Shared leaderboard, refreshed every 12 seconds.
- Mobile-friendly layout.

## Important: activate the shared leaderboard

GitHub Pages hosts static files. It cannot, by itself, securely store scores shared by 164 people. This project uses Supabase's free tier as the shared database.

### 1. Create a Supabase project
1. Go to https://supabase.com and create a free project.
2. Open **SQL Editor** in the Supabase dashboard.
3. Choose **New query**.
4. Copy all contents of `supabase.sql` into the editor and click **Run**.

The SQL creates the leaderboard table and a database function. The function checks the 20 answers and calculates the score on the server. A unique database constraint prevents the same username from submitting twice (case-insensitive).

### 2. Add your Supabase connection
1. In Supabase, open **Project Settings → API** (sometimes shown as **Data API**).
2. Copy the **Project URL**.
3. Copy the **anon / publishable key**. Never use a `service_role` or secret key in a public website.
4. Open `index.html` and find:
   ```js
   const SUPABASE_URL = "https://bjongtttvwkdlpucssmq.supabase.co";
   const SUPABASE_ANON_KEY = "sb_publishable_JAUFk8Ips7LdaC9v7FQgwQ_GUpdLTgF"; // paste your sb_publishable_... key here
   ```
5. Paste your Project URL and anon/publishable key between the quotes. Save the file.

### 3. Publish with GitHub Pages
1. Create a new GitHub repository, e.g. `anime-grandmaster`.
2. Upload `index.html` to the repository's root.
3. Open **Settings → Pages**.
4. Under **Build and deployment**, choose **Deploy from a branch**.
5. Choose branch `main`, folder `/ (root)`, then Save.
6. Wait for GitHub Pages to publish and share the generated `https://YOUR-USERNAME.github.io/anime-grandmaster/` link in your GC.

## Run it locally
Open `index.html` in a browser after adding the Supabase details. It needs an internet connection to reach Supabase and Google Fonts.

## Fair-play notes
- Username matching is case-insensitive, so `Piko` and `piko` count as the same entry.
- The database function calculates the score from the answer choices; the answer key is not sent to the browser.
- The quiz is designed for a friendly GC competition, not a high-stakes contest. A public GC username is not identity verification: someone could submit using another member's name first. Agree on a start/end window and ask members to use their exact GC display names.
- The leaderboard displays the top 100 submissions. Ties are ordered by earlier submission.
- Anyone can read the public leaderboard. Do not collect real names, phone numbers, email addresses, or other private details.

## Customising
Edit the `questions` array in `index.html` to change wording/options. If you change the correct answer for any question, update the corresponding zero-based answer index in `answer_key` in `supabase.sql` too. Keep the two lists in the same order.
