# VOTER.INFO চালু করার নির্দেশিকা

## প্যাকেজে কী আছে
- `index.html`: পূর্ণাঙ্গ হোমপেজ ও লগইন/রেজিস্ট্রেশন UI
- `style.css`: মোবাইল-ফ্রেন্ডলি ডিজাইন
- `app.js`: Supabase Auth সংযোগের কোড
- `supabase-schema.sql`: ডেটাবেজ টেবিল ও প্রাথমিক নিরাপত্তা নীতি

## ১. ওয়েবসাইট প্রকাশ
GitHub repository-তে ZIP নয়, ZIP খুলে ভেতরের চারটি মূল ফাইল repository root-এ আপলোড করুন: `index.html`, `style.css`, `app.js`, `supabase-schema.sql`। GitHub → Settings → Pages → Deploy from a branch → `main` → `/(root)` → Save।

## ২. ডেটাবেজ তৈরি
1. https://supabase.com এ অ্যাকাউন্ট খুলে New project তৈরি করুন।
2. Project → SQL Editor খুলুন।
3. `supabase-schema.sql` ফাইলের সম্পূর্ণ SQL পেস্ট করে Run করুন।
4. Project Settings → API থেকে Project URL এবং anon/public key কপি করুন।

## ৩. Auth সংযোগ
`app.js` ফাইলে:
- `PASTE_YOUR_SUPABASE_PROJECT_URL` এর জায়গায় Project URL দিন।
- `PASTE_YOUR_SUPABASE_ANON_KEY` এর জায়গায় anon/public key দিন।
এগুলোই browser-এ ব্যবহারের জন্য public anon key; কখনো `service_role` key দেবেন না।

## ৪. প্রথম Admin
প্রথমে ওয়েবসাইট থেকে নিজের ইমেইল দিয়ে নিবন্ধন করুন। Supabase → Authentication → Users থেকে নিজের UUID নিন। SQL Editor-এ নিচের কমান্ড চালান (UUID নিজেরটি বসিয়ে):
`update public.profiles set role='admin', status='active' where id='YOUR-USER-UUID';`
তারপর লগইন করুন। Admin role কখনো public registration form থেকে নির্বাচনযোগ্য নয়।

## ৫. গুরুত্বপূর্ণ
এই প্যাকেজে login/register Supabase যুক্ত করার পর কাজ করবে। Role-specific dashboards, admin approval UI, file storage, email verification settings, password reset, audit log এবং production security review এখনও আলাদা করে সম্পন্ন করতে হবে। বাস্তব ব্যবহারকারীর তথ্য যোগ করার আগে পরীক্ষা করুন।

ভোটারের রাজনৈতিক পছন্দ, গোপন ভোট, ভোট দেওয়ার সম্ভাবনা বা রাজনৈতিক প্রোফাইল সংরক্ষণ/অনুমান করবেন না। ব্যক্তিগত তথ্য সংগ্রহে সম্মতি, প্রয়োজনীয়তা, সীমিত প্রবেশাধিকার, সংরক্ষণসীমা ও মুছে ফেলার ব্যবস্থা রাখুন।
