// Motor Web Audio API para o afinador do H5 CCB Cifra (Safari iOS / Chrome / Edge)
(function () {
  let audioCtx = null;
  let micStream = null;
  let micSource = null;
  let analyser = null;
  let sampleBuffer = null;
  let lastError = null;

  function ensureAudioContext() {
    const AudioContextClass = window.AudioContext || window.webkitAudioContext;
    if (!AudioContextClass) {
      throw new Error('Web Audio API não suportada neste navegador.');
    }
    if (!audioCtx) {
      audioCtx = new AudioContextClass();
    }
    if (audioCtx.state === 'suspended') {
      audioCtx.resume();
    }
    return audioCtx;
  }

  window.H5Tuner = {
    playTone: function (frequencyHz) {
      try {
        const ctx = ensureAudioContext();
        const now = ctx.currentTime;
        const duration = 1.7;

        const masterGain = ctx.createGain();
        masterGain.gain.setValueAtTime(0.0001, now);
        masterGain.gain.linearRampToValueAtTime(0.36, now + 0.015);
        masterGain.gain.exponentialRampToValueAtTime(0.0008, now + duration);
        masterGain.connect(ctx.destination);

        const harmonics = [
          { mult: 1, gain: 0.65, type: 'triangle' },
          { mult: 2, gain: 0.24, type: 'sine' },
          { mult: 3, gain: 0.11, type: 'sine' },
        ];

        harmonics.forEach(function (h) {
          const osc = ctx.createOscillator();
          const g = ctx.createGain();
          osc.type = h.type;
          osc.frequency.setValueAtTime(frequencyHz * h.mult, now);
          g.gain.setValueAtTime(h.gain, now);
          osc.connect(g);
          g.connect(masterGain);
          osc.start(now);
          osc.stop(now + duration + 0.05);
        });
      } catch (e) {
        lastError = String(e && e.message ? e.message : e);
      }
    },

    startMic: async function () {
      lastError = null;
      try {
        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
          lastError =
            'O navegador bloqueou o acesso ao microfone. No Safari/iPhone é obrigatório usar HTTPS (ou localhost).';
          return 0;
        }
        const ctx = ensureAudioContext();
        await ctx.resume();

        micStream = await navigator.mediaDevices.getUserMedia({
          audio: {
            echoCancellation: false,
            noiseSuppression: false,
            autoGainControl: false,
          },
          video: false,
        });

        micSource = ctx.createMediaStreamSource(micStream);
        analyser = ctx.createAnalyser();
        analyser.fftSize = 2048;
        sampleBuffer = new Float32Array(analyser.fftSize);
        micSource.connect(analyser);

        return ctx.sampleRate || 44100;
      } catch (e) {
        const name = e && e.name ? e.name : '';
        if (name === 'NotAllowedError' || name === 'PermissionDeniedError') {
          lastError = 'Permissão de microfone negada. Libere o acesso nas configurações do navegador.';
        } else {
          lastError =
            'Não foi possível iniciar o microfone. No Safari/iOS, acesse por HTTPS para usar o afinador por microfone.';
        }
        return 0;
      }
    },

    getSamples: function () {
      if (!analyser || !sampleBuffer) return null;
      analyser.getFloatTimeDomainData(sampleBuffer);
      return sampleBuffer;
    },

    stopMic: function () {
      if (micSource) {
        try {
          micSource.disconnect();
        } catch (_) {}
        micSource = null;
      }
      if (micStream) {
        micStream.getTracks().forEach(function (t) {
          t.stop();
        });
        micStream = null;
      }
      analyser = null;
      sampleBuffer = null;
    },

    getLastError: function () {
      return lastError;
    },
  };
})();
