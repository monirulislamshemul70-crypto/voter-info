// VOTER.INFO frontend. Configure Supabase below before enabling real accounts.
const SUPABASE_URL = "PASTE_YOUR_SUPABASE_PROJECT_URL";
const SUPABASE_ANON_KEY = "PASTE_YOUR_SUPABASE_ANON_KEY";
const configured = SUPABASE_URL.startsWith("https://") && !SUPABASE_ANON_KEY.startsWith("PASTE_");
const db = configured && window.supabase ? window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY) : null;

const modal = document.getElementById("authModal");
const form = document.getElementById("authForm");
const msg = document.getElementById("formMessage");
let mode = "login";

function openModal(nextMode="login", role=null){
  mode=nextMode;
  modal.classList.add("show");
  modal.setAttribute("aria-hidden","false");
  document.getElementById("nameWrap").classList.toggle("hidden",mode!=="register");
  document.getElementById("roleWrap").classList.toggle("hidden",mode!=="register");
  document.getElementById("modalTitle").textContent=mode==="login"?"অ্যাকাউন্টে প্রবেশ":"অ্যাকাউন্টের অনুরোধ";
  document.getElementById("modalDesc").textContent=mode==="login"?"নিবন্ধিত ইমেইল ও পাসওয়ার্ড ব্যবহার করুন।":"তথ্য দিয়ে নিবন্ধনের অনুরোধ পাঠান। অ্যাডমিন অনুমোদনের পর অ্যাকাউন্টের ভূমিকা সক্রিয় হবে।";
  document.getElementById("submitAuth").textContent=mode==="login"?"লগইন":"নিবন্ধনের অনুরোধ পাঠান";
  document.getElementById("switchAuth").classList.toggle("hidden",mode==="register");
  document.getElementById("password").autocomplete=mode==="login"?"current-password":"new-password";
  if(role && role!=="admin") document.getElementById("role").value=role;
  msg.textContent="";
}

function closeModal(){
  modal.classList.remove("show");
  modal.setAttribute("aria-hidden","true");
}

document.querySelectorAll("[data-open]").forEach(b=>b.addEventListener("click",()=>openModal(b.dataset.open,b.dataset.role)));
document.getElementById("closeModal").addEventListener("click",closeModal);
modal.addEventListener("click",e=>{if(e.target===modal)closeModal()});
document.getElementById("switchBtn").addEventListener("click",()=>openModal("register"));

form.addEventListener("submit",async e=>{
 e.preventDefault();

 const email=document.getElementById("email").value.trim();
 const password=document.getElementById("password").value;

 if(!db){
   msg.textContent="অ্যাকাউন্ট ব্যবস্থা চালুর আগে Supabase URL ও anon key app.js ফাইলে যুক্ত করতে হবে। সেটআপ নির্দেশিকা দেখুন।";
   return;
 }

 const button=document.getElementById("submitAuth");
 button.disabled=true;
 msg.textContent="অনুগ্রহ করে অপেক্ষা করুন…";

 try{
  if(mode==="login"){
   const {data,error}=await db.auth.signInWithPassword({email,password});
   if(error)throw error;

   const {data:profile,error:profileError}=await db.from("profiles").select("full_name,role,status").eq("id",data.user.id).single();
   if(profileError)throw profileError;

   if(profile.status!=="active"){
     await db.auth.signOut();
     throw new Error("আপনার অ্যাকাউন্ট এখনো অ্যাডমিন অনুমোদনের অপেক্ষায় আছে।");
   }

   msg.textContent=`স্বাগতম, ${profile.full_name||"ব্যবহারকারী"}। ভূমিকা: ${profile.role}।`;

  }else{
   const full_name=document.getElementById("fullName").value.trim();
   const role=document.getElementById("role").value;

   if(!full_name)throw new Error("আপনার পূর্ণ নাম লিখুন।");

   const {data,error}=await db.auth.signUp({
     email,
     password,
     options:{data:{full_name,requested_role:role}}
   });

   if(error)throw error;

   msg.textContent="নিবন্ধনের অনুরোধ গ্রহণ করা হয়েছে। ইমেইল যাচাই এবং অ্যাডমিন অনুমোদনের পর প্রবেশাধিকার সক্রিয় হবে।";
  }

 }catch(err){
   msg.textContent=err.message||"এই মুহূর্তে কাজটি সম্পন্ন করা যায়নি।";
 }finally{
   button.disabled=false;
 }
});
