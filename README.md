# K-Line Shifter

iPad web app for shifting K-Line irrigation pods.

- `public/index.html`: the whole app
- `supabase/migrations/`: the online backup database (Supabase project `k-line-shifter`)
- `netlify.toml`: tells Netlify to publish `public/`

The paddock map and shift records are not stored here. They live on the iPad, with a backup in Supabase behind a sign-in.

Saved data names on the iPad: `sets`, `cur`, `geo`, `img`. Keep them, or convert old data.
.
