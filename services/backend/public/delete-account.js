import {initializeApp} from 'https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js';
import {getAuth,signInWithEmailAndPassword,signInWithPopup,GoogleAuthProvider,onAuthStateChanged,signOut} from 'https://www.gstatic.com/firebasejs/11.10.0/firebase-auth.js';
const status=document.querySelector('#status');
try{
const response=await fetch('/api/public-config'),config=await response.json();
if(!config.firebase||!config.privacyApproved)throw Error('Account deletion is not deployed yet. Please use the app or contact the developer.');
const auth=getAuth(initializeApp(config.firebase));
// Require a fresh sign-in for this page, even when a prior browser session exists.
await signOut(auth);
onAuthStateChanged(auth,user=>{document.querySelector('#delete').hidden=!user;document.querySelector('#account').textContent=user?`Signed in as ${user.email||'your account'}`:'';});
document.querySelector('#signin').onsubmit=async e=>{e.preventDefault();try{await signInWithEmailAndPassword(auth,document.querySelector('#email').value,document.querySelector('#password').value);status.textContent='Signed in. Confirm deletion below.';}catch{status.textContent='Could not sign in. Check your details and try again.';}finally{document.querySelector('#password').value='';}};
document.querySelector('#google').onclick=async()=>{try{await signInWithPopup(auth,new GoogleAuthProvider());status.textContent='Signed in. Confirm deletion below.';}catch{status.textContent='Google sign-in did not complete.';}};
document.querySelector('#erase').onclick=async()=>{
const button=document.querySelector('#erase');if(document.querySelector('#confirmation').value!=='DELETE'){status.textContent='Type DELETE to confirm.';return;}
if(!auth.currentUser){status.textContent='Sign in first.';return;}
button.disabled=true;status.textContent='Deleting your account and data…';
try{const token=await auth.currentUser.getIdToken(true);const r=await fetch('/api/v1/account/delete',{method:'POST',headers:{'Content-Type':'application/json',Authorization:`Bearer ${token}`},body:JSON.stringify({confirmation:'DELETE'})});const result=await r.json();if(!r.ok||result.deleted!==true)throw Error(result.error||'Deletion did not complete. Sign in again and retry.');await signOut(auth);status.textContent='Your API data and sign-in account have been deleted. Clear Saathi app storage on your devices to remove local-only data.';}catch(e){status.textContent=e.message||'Deletion could not be completed. Please retry.';}finally{button.disabled=false;}
};
}catch(e){status.textContent=e.message;}
