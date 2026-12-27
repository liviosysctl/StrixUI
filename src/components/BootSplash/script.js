
(function () {
  var s = document.getElementById('splash'), msg = document.getElementById('msg'), pass = document.getElementById('pass'), pp = document.getElementById('pp');
  var names = ['boot', 'pass', 'wrong', 'off'];
  // Preview only: a start of six seconds, again and again
  var owl = s.querySelector('.owl'), still = matchMedia('(prefers-reduced-motion: reduce)').matches, since = 0, at = 0.5;
  function step(now) {
    var dt = Math.min(50, now - since); since = now;
    if (s.getAttribute('data-state') === 'boot') { at = at > 1.2 ? 0 : at + dt / 6000; owl.style.setProperty('--at', Math.min(1, at)); }
    requestAnimationFrame(step);
  }
  if (!still) requestAnimationFrame(step);
  function set(i) {
    s.setAttribute('data-state', names[i]);
    pass.removeAttribute('data-state'); msg.textContent = 'Enter the passphrase for this disk'; pp.value = i === 2 ? '' : pp.value;
    if (i === 2) { pass.setAttribute('data-state', 'error'); msg.textContent = 'Wrong passphrase. Try again.'; var b = pp.parentNode; b.classList.remove('k-shake'); void b.offsetWidth; b.classList.add('k-shake'); }
    if (i === 1) pp.value = 'correct horse';
  }
  document.getElementById('state').addEventListener('change', function (e) { set(e.detail.index); });
})();
