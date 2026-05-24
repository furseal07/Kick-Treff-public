(function () {
  function easeOutCubic(t) {
    return 1 - Math.pow(1 - t, 3);
  }

  function animateCounters() {
    var counters = document.querySelectorAll('.js-count[data-count-target]');

    counters.forEach(function (counter) {
      var rawTarget = counter.getAttribute('data-count-target') || '0';
      var target = parseInt(String(rawTarget).replace(/,/g, ''), 10);

      if (isNaN(target)) {
        target = 0;
      }

      var duration = 1200;
      var startTime = null;

      counter.textContent = '0';

      function frame(now) {
        if (!startTime) {
          startTime = now;
        }

        var progress = Math.min((now - startTime) / duration, 1);
        var eased = easeOutCubic(progress);
        var value = Math.round(target * eased);

        counter.textContent = value.toLocaleString('ko-KR');

        if (progress < 1) {
          requestAnimationFrame(frame);
        } else {
          counter.textContent = target.toLocaleString('ko-KR');
        }
      }

      requestAnimationFrame(frame);
    });
  }

  function activateFeature(items, index) {
    items.forEach(function (item, itemIndex) {
      item.classList.toggle('highlight', itemIndex === index);
    });
  }

  function initFeatureRotation() {
    var items = Array.prototype.slice.call(
      document.querySelectorAll('.right-panel .feature-item')
    );

    if (!items.length) {
      return;
    }

    var currentIndex = 0;

    items.forEach(function (item, index) {
      if (item.classList.contains('highlight')) {
        currentIndex = index;
      }
    });

    activateFeature(items, currentIndex);

    var timer = setInterval(function () {
      currentIndex = (currentIndex + 1) % items.length;
      activateFeature(items, currentIndex);
    }, 1900);

    /*
      마우스로 특정 항목에 올리면 해당 항목을 즉시 강조.
      자동 회전은 계속 유지.
    */
    items.forEach(function (item, index) {
      item.addEventListener('mouseenter', function () {
        currentIndex = index;
        activateFeature(items, currentIndex);
      });
    });

    /*
      혹시 페이지 이동 직전에 interval 정리.
    */
    window.addEventListener('beforeunload', function () {
      clearInterval(timer);
    });
  }

  document.addEventListener('DOMContentLoaded', function () {
    animateCounters();
    initFeatureRotation();
  });
})();