// assets/js/pronounce.js
let currentPronounceAudio = null;
let currentPronounceEl = null;

function playPronunciation(el) {
  if (currentPronounceAudio) {
    currentPronounceAudio.pause();
    currentPronounceAudio.currentTime = 0;
    if (currentPronounceEl) currentPronounceEl.classList.remove('is-playing');
  }

  const src = el.getAttribute('data-audio');
  if (!src) return;

  currentPronounceAudio = new Audio(src);
  currentPronounceEl = el;
  el.classList.add('is-playing');

  currentPronounceAudio.play().catch(err => {
    console.warn('音频播放失败:', err);
    el.classList.remove('is-playing');
  });

  currentPronounceAudio.onended = () => {
    el.classList.remove('is-playing');
    currentPronounceEl = null;
  };
}

document.addEventListener('keydown', (e) => {
  if ((e.key === 'Enter' || e.key === ' ') && e.target.classList.contains('lr-ipa-pronounce')) {
    e.preventDefault();
    playPronunciation(e.target);
  }
});
