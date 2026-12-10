var log = Kit.log(document.getElementById('log')), n = 0;
var come = [['info', 'llm-01', 'llama-server: qwen3.5-9b loaded on CUDA0 in 4.2 s'], ['info', 'ci-01', 'runner: job 412 passed in 3 min 08 s'], ['warning', 'hv-02', 'zfs: pool incus is 81% full']];
setInterval(function () {
  var c = come[n++ % come.length], d = new Date();
  log.add({ time: d.toTimeString().slice(0, 8), level: c[0], host: c[1], text: c[2] });
}, 2600);
