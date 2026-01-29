
window.addEventListener('message', (e) => {
  const data = e.data || {};
  if (data.action === 'money_toast') {
    showToast(data.message || '', !!data.success, data.title || null);
  }
});

function showToast(message, success, title){
  const wrap = document.getElementById('toasts');
  const div = document.createElement('div');
  div.className = 'toast ' + (success ? 'success' : 'err');
  if (title){
    const t = document.createElement('div');
    t.className = 'title';
    t.innerText = title;
    div.appendChild(t);
  }
  const m = document.createElement('div');
  m.innerText = message;
  div.appendChild(m);
  wrap.appendChild(div);
  setTimeout(()=>{ div.remove(); }, 3500);
}
