const db = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const JOBS = ['IT / Software Development','Software Testing / QA','Data Entry','Back Office','Work From Home','Customer Support','Sales and Marketing','Banking and Finance','Government Jobs','Engineering','Delivery Jobs','Driver Jobs','Office Administration','Other'];
// [key, label, type or options, required, step]
const FIELDS = [
 ['full_name','Full name','text',1,0],['mobile','Mobile number','tel',1,0],['alt_mobile','Alternative mobile','tel',0,0],
 ['email','Email address','email',1,0],['dob','Date of birth','date',1,0],['gender','Gender',['Female','Male','Other','Prefer not to say'],1,0],
 ['state','State','text',1,1],['district','District','text',1,1],['city','City','text',1,1],['area','Area / village','text',0,1],['pin','PIN code','text',1,1],
 ['job_type','What type of job are you looking for? (pick or type)','jobs',1,2],['preferred_location','Preferred job location','text',0,2],
 ['expected_salary','Expected salary (₹ per month)','text',0,2],['experience','Work experience','text',0,2],['qualification','Qualification','text',1,2],
 ['experience_type','Fresher or experienced',['Fresher','Experienced'],1,2],['work_mode','Work type',['Full-time','Part-time','Work From Home'],1,2]
];
const $ = s => document.querySelector(s);
const esc = v => String(v ?? '').replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const age = d => { const b = new Date(d), n = new Date(); return n.getFullYear()-b.getFullYear() - (n < new Date(n.getFullYear(), b.getMonth(), b.getDate())); };
const jobList = `<datalist id="jobs">${JOBS.map(j=>`<option value="${j}">`).join('')}</datalist>`;
function field([k,label,type,req], val='') {
 const a = `name="${k}" ${req?'required':''}`;
 const pat = {mobile:'[6-9][0-9]{9}',alt_mobile:'[6-9][0-9]{9}',pin:'[1-9][0-9]{5}'}[k];
 const input = Array.isArray(type)
  ? `<select ${a}><option value="">Select</option>${type.map(o=>`<option ${o===val?'selected':''}>${o}</option>`).join('')}</select>`
  : `<input ${a} value="${esc(val)}" type="${type==='jobs'?'text':type}" ${type==='jobs'?'list="jobs"':''} ${pat?`pattern="${pat}" inputmode="numeric"`:''} maxlength="100">`;
 return `<label>${label}${req?' *':''}${input}</label>`;
}
