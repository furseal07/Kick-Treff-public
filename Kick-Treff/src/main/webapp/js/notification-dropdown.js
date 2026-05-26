/**
 * KICK-TREFF · 알림 드롭다운
 * footer.jsp </body> 직전에 포함
 */
(function () {
  'use strict';

  /* contextPath: header.jsp <meta name="ctx"> 에서 읽음 */
  var CTX = (document.querySelector('meta[name="ctx"]') || {}).content || '';

  var wrap       = document.getElementById('notifWrap');
  var btn        = document.getElementById('notifBtn');
  var dropdown   = document.getElementById('notifDropdown');
  var list       = document.getElementById('notifList');
  var badge      = document.getElementById('notifBadge');
  var countBadge = document.getElementById('notifCountBadge');
  var readAllBtn = document.getElementById('notifReadAll');

  var _unreadCount = 0;
  /* 비로그인 시 요소 없으면 종료 */
  if (!btn || !dropdown) return;

  var loaded = false;

  /* ── 타입별 아이콘 매핑 ── */
  var ICON_MAP = {
    MATCH:     { emoji: '⚽', cls: 'type-match' },
    TEAM:      { emoji: '🏅', cls: 'type-team' },
    RANK:      { emoji: '📈', cls: 'type-rank' },
    COMMUNITY: { emoji: '💬', cls: 'type-community' },
    EVAL:      { emoji: '⚠️', cls: 'type-eval' },
	CLUBNOTICE: { emoji: '📢', cls: 'type-clubnotice' },
	CHAT:       { emoji: '📩', cls: 'type-chat' }
  };

  /* ── 열기 / 닫기 ── */
  btn.addEventListener('click', function (e) {
    e.stopPropagation();
    var opening = !dropdown.classList.contains('is-open');
    dropdown.classList.toggle('is-open', opening);
    btn.setAttribute('aria-expanded', String(opening));
    if (opening && !loaded) fetchNotifications();
  });

  /* ── 외부 클릭 시 닫기 ── */
  document.addEventListener('click', function (e) {
    if (wrap && !wrap.contains(e.target)) {
      dropdown.classList.remove('is-open');
      btn.setAttribute('aria-expanded', 'false');
    }
  });

  /* ── ESC로 닫기 ── */
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
      dropdown.classList.remove('is-open');
      btn.setAttribute('aria-expanded', 'false');
      btn.focus();
    }
  });

  /* ── 알림 목록 fetch ── */
  function fetchNotifications() {
    list.innerHTML = '<li class="bs-notif-state">불러오는 중...</li>';

    fetch(CTX + '/notifications/recent.do?limit=5', {
      headers: { 'X-Requested-With': 'XMLHttpRequest' }
    })
      .then(function (r) {
        if (!r.ok) throw new Error('network');
        return r.json();
      })
      .then(function (data) {
        if (data.result === 'logout') return; /* 세션 만료 시 조용히 종료 */
        loaded = true;
        renderList(data.notifications || []);
        updateBadge(data.unreadCount || 0);
      })
      .catch(function () {
        list.innerHTML = '<li class="bs-notif-state">알림을 불러올 수 없습니다.</li>';
      });
  }

 
 
  
  /* ── 목록 렌더링 ── */
  function renderList(items) {
    if (!items.length) {
      list.innerHTML = '<li class="bs-notif-state">새 알림이 없습니다.</li>';
      return;
    }

	list.innerHTML = items.map(function (n) {
	    var icon = ICON_MAP[n.type] || { emoji: '🔔', cls: 'type-default' };
	    return '<li class="bs-notif-item' + (n.isRead ? '' : ' unread') + '"'
	        + ' data-id="' + esc(String(n.id)) + '"'
	        + ' data-link="' + esc(n.link || '') + '"'   // ← 여기
	        + ' tabindex="0" role="button"'
	        + ' aria-label="' + esc(n.message) + '">'
	        + '<span class="bs-notif-icon ' + icon.cls + '" aria-hidden="true">' + icon.emoji + '</span>'
	        + '<span class="bs-notif-body">'
	        + '<span class="bs-notif-msg">' + esc(n.message) + '</span>'
	        + '<span class="bs-notif-time">' + relativeTime(n.createdAt) + '</span>'
	        + '</span>'
	        + (n.isRead ? '' : '<span class="bs-notif-dot" aria-hidden="true"></span>')
	        + '</li>';
	}).join('');

    /* 클릭 / 키보드 이벤트 */
	// 2. forEach 안의 activate 수정
	list.querySelectorAll('.bs-notif-item').forEach(function (el) {
	    function activate() {
	        var id = el.dataset.id;
	        var link = el.dataset.link;    // ← 추가
	        markRead(id, el);
	        if (link) window.location.href = CTX + link;  // ← 추가
	    }
	    el.addEventListener('click', activate);
	    el.addEventListener('keydown', function (e) {
	        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); activate(); }
	    });
	});
  }

  /* ── 단건 읽음 처리 ── */
  function markRead(id, el) {
    if (!el.classList.contains('unread')) return;
    fetch(CTX + '/notifications/markRead.do?id=' + id, {
      method: 'POST',
      headers: { 'X-Requested-With': 'XMLHttpRequest' }
    }).then(function (r) { return r.json(); })
      .then(function (data) {
        if (data.result !== 'success') return;
        el.classList.remove('unread');
        var dot = el.querySelector('.bs-notif-dot');
        if (dot) dot.remove();
        updateBadge(Math.max(0, currentUnread() - 1));
      });
  }

  /* ── 전체 읽음 ── */
  if (readAllBtn) {
    readAllBtn.addEventListener('click', function () {
      fetch(CTX + '/notifications/readAll.do', {
        method: 'POST',
        headers: { 'X-Requested-With': 'XMLHttpRequest' }
      }).then(function (r) { return r.json(); })
        .then(function (data) {
          if (data.result !== 'success') return;
          list.querySelectorAll('.bs-notif-item.unread').forEach(function (el) {
            el.classList.remove('unread');
            var dot = el.querySelector('.bs-notif-dot');
            if (dot) dot.remove();
          });
          updateBadge(0);
        });
    });
  }

  /* ── 배지 업데이트 ── */
  function updateBadge(count) {
    _unreadCount = count;
    if (badge) {
      badge.textContent = '';
      badge.style.display = count > 0 ? 'block' : 'none';
    }
  }

  function currentUnread() {
    return _unreadCount;
  }
  /* ── 유틸: HTML 이스케이프 ── */
  function esc(str) {
    return String(str).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  /* ── 유틸: 상대 시간 ── */
  function relativeTime(iso) {
    var diff = Math.floor((Date.now() - new Date(iso).getTime()) / 1000);
    if (diff < 60)    return '방금 전';
    if (diff < 3600)  return Math.floor(diff / 60) + '분 전';
    if (diff < 86400) return Math.floor(diff / 3600) + '시간 전';
    return Math.floor(diff / 86400) + '일 전';
  }

  /* ── 페이지 로드 시 미읽음 카운트만 먼저 ── */
  fetch(CTX + '/notifications/unreadCount.do', {
    headers: { 'X-Requested-With': 'XMLHttpRequest' }
  })
    .then(function (r) { return r.json(); })
    .then(function (data) {
      if (data.result === 'success') updateBadge(data.unreadCount || 0);
    })
    .catch(function () { /* 실패해도 무시 */ });

})();

/**
 * KICK-TREFF · 프로필 드롭다운
 * 알림 드롭다운과 동일한 방식으로 열고 닫기
 */
(function () {
  'use strict';

  var wrap = document.getElementById('profileWrap');
  var btn = document.getElementById('profileBtn');
  var dropdown = document.getElementById('profileDropdown');

  if (!wrap || !btn || !dropdown) return;

  btn.addEventListener('click', function (e) {
    e.stopPropagation();

    var opening = !dropdown.classList.contains('is-open');

    /* 프로필 열 때 알림창은 닫기 */
    var notifDropdown = document.getElementById('notifDropdown');
    var notifBtn = document.getElementById('notifBtn');

    if (notifDropdown) {
      notifDropdown.classList.remove('is-open');
    }

    if (notifBtn) {
      notifBtn.setAttribute('aria-expanded', 'false');
    }

    dropdown.classList.toggle('is-open', opening);
    btn.setAttribute('aria-expanded', String(opening));
  });

  dropdown.addEventListener('click', function (e) {
    e.stopPropagation();
  });

  document.addEventListener('click', function (e) {
    if (!wrap.contains(e.target)) {
      dropdown.classList.remove('is-open');
      btn.setAttribute('aria-expanded', 'false');
    }
  });

  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
      dropdown.classList.remove('is-open');
      btn.setAttribute('aria-expanded', 'false');
      btn.focus();
    }
  });
})();