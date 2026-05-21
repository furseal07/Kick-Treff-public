<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  COM-MAIN-02 · main/serviceIntro.jsp
  서비스 소개 페이지

  추천 URL:  /main/serviceIntro.do
  추천 View: /WEB-INF/views/main/serviceIntro.jsp

  특징:
    - 로그인 여부와 무관하게 접근 가능
    - 정적 안내 페이지
    - 주요 기능, 타겟 사용자, 이용 흐름, 문의 링크 포함
    - KICK-TREFF 다크/라임 디자인 시스템 적용
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="pageTitle" value="서비스 소개" />
<c:set var="activeNav" value="about" />
<c:set var="pageCss" value="service-intro.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="si-page">

  <%-- HERO --%>
  <section class="si-hero" id="top">
    <div class="si-hero-bg" aria-hidden="true"></div>

    <div class="si-hero-left">
      <div class="si-eyebrow">SERVICE INTRO</div>
      <h1 class="si-hero-title">
        FOOTBALL<br>
        MEETS <span>CONTROL</span>
      </h1>
      <p class="si-hero-desc">
        KICK-TREFF는 아마추어 축구팀과 풋살팀을 위한 통합 관리 플랫폼입니다.
        팀 운영, 매치 매칭, 경기 기록, 랭킹, 커뮤니티와 고객센터까지 하나의 흐름으로 연결합니다.
      </p>

      <div class="si-stat-strip" aria-label="서비스 주요 수치">
        <div class="si-stat">
          <div class="si-stat-num">${totalClubCount}</div>
          <div class="si-stat-label">등록 팀</div>
        </div>
        <div class="si-stat">
          <div class="si-stat-num">${totalUserCount }</div>
          <div class="si-stat-label">플레이어</div>
        </div>
        <div class="si-stat">
          <div class="si-stat-num">${totalGameCount}</div>
          <div class="si-stat-label">이번 달 경기</div>
        </div>
      </div>
    </div>

    <div class="si-hero-right">
      <div class="si-console">
        <div class="si-console-top">
          <span class="dot lime"></span>
          <span class="dot"></span>
          <span class="dot"></span>
          <span class="si-console-label">KICK-TREFF OPERATION</span>
        </div>
        <div class="si-console-body">
          <div class="si-feature-line on">
            <span class="num">01</span>
            <div>
              <strong>팀 통합 관리</strong>
              <p>팀 생성, 팀원 관리, 팀 게시판, 출석과 스탯을 한 곳에서 관리합니다.</p>
            </div>
          </div>
          <div class="si-feature-line">
            <span class="num">02</span>
            <div>
              <strong>스마트 매칭</strong>
              <p>지역, 티어, 종목 기준으로 공정한 팀간 매치를 찾고 신청합니다.</p>
            </div>
          </div>
          <div class="si-feature-line">
            <span class="num">03</span>
            <div>
              <strong>공식 경기 기록</strong>
              <p>심판 계정이 경기 결과와 개인 기록을 입력해 데이터 신뢰도를 높입니다.</p>
            </div>
          </div>
          <div class="si-feature-line">
            <span class="num">04</span>
            <div>
              <strong>랭킹과 티어</strong>
              <p>골, 어시스트, MOM, 매너 점수로 개인과 팀의 성장 지표를 확인합니다.</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>

  <%-- QUICK NAV --%>
  <nav class="si-quick" aria-label="서비스 소개 빠른 이동">
    <a href="#value">핵심 가치</a>
    <a href="#users">사용자 유형</a>
    <a href="#flow">이용 흐름</a>
    <a href="#modules">주요 기능</a>
    <a href="#contact">문의하기</a>
  </nav>

  <%-- VALUE --%>
  <section class="si-section" id="value">
    <div class="si-section-head">
      <div class="si-section-kicker">01 · CORE VALUE</div>
      <h2 class="si-section-title">운영은 간단하게,<br>경기는 더 공정하게.</h2>
      <p class="si-section-desc">
        단톡방과 엑셀에 흩어진 팀 운영 정보를 플랫폼 안으로 모으고,
        객관적인 경기 기록과 데이터 기반 랭킹으로 아마추어 축구의 신뢰도를 높입니다.
      </p>
    </div>

    <div class="si-value-grid">
      <article class="si-value-card">
        <span class="si-card-num">01</span>
        <div class="si-card-icon">🧭</div>
        <h3>All-in-One 통합 관리</h3>
        <p>팀 생성, 팀원 모집, 가입 승인, 팀 게시판, 매치 일정까지 운영자가 반복하던 일을 한 화면에서 처리합니다.</p>
      </article>
      <article class="si-value-card">
        <span class="si-card-num">02</span>
        <div class="si-card-icon">📈</div>
        <h3>데이터 기반 동기부여</h3>
        <p>경기 수, 골, 어시스트, MOM, 매너 점수, 티어를 누적해 사용자의 성장을 시각적으로 보여줍니다.</p>
      </article>
      <article class="si-value-card">
        <span class="si-card-num">03</span>
        <div class="si-card-icon">🛡</div>
        <h3>공정성과 신뢰성 확보</h3>
        <p>심판 계정이 공식 스코어와 경기 기록을 입력하고, 매너 투표와 리뷰로 비매너 플레이를 줄입니다.</p>
      </article>
    </div>
  </section>

  <%-- USERS --%>
  <section class="si-section si-section-dark" id="users">
    <div class="si-section-head compact">
      <div class="si-section-kicker">02 · TARGET USERS</div>
      <h2 class="si-section-title">누구를 위한 서비스인가요?</h2>
    </div>

    <div class="si-user-grid">
      <article class="si-user-card leader">
        <div class="si-user-code">LDR</div>
        <h3>클럽장</h3>
        <p>팀 창단, 팀원 관리, 가입 신청 승인, 매치 개설과 팀 게시판 운영이 필요한 동호회 운영진.</p>
        <ul>
          <li>팀 생성 및 정보 관리</li>
          <li>가입 신청 승인/거절</li>
          <li>매치 개설 및 신청 관리</li>
        </ul>
      </article>
      <article class="si-user-card player">
        <div class="si-user-code">USR</div>
        <h3>일반 플레이어</h3>
        <p>팀을 찾거나 소속팀에서 경기에 참여하고, 개인 스탯과 티어를 누적하고 싶은 사용자.</p>
        <ul>
          <li>팀 찾기와 가입 신청</li>
          <li>개인 대시보드와 스탯</li>
          <li>커뮤니티와 1:1 문의</li>
        </ul>
      </article>
    </div>
  </section>

  <%-- FLOW --%>
  <section class="si-section" id="flow">
    <div class="si-section-head">
      <div class="si-section-kicker">03 · HOW IT WORKS</div>
      <h2 class="si-section-title">가입부터 경기 기록까지<br>하나의 흐름으로.</h2>
    </div>

    <div class="si-flow">
      <div class="si-flow-step">
        <div class="si-flow-no">01</div>
        <h3>회원가입</h3>
        <p>기본 정보와 주 포지션을 등록하고 KICK-TREFF 계정을 생성합니다.</p>
      </div>
      <div class="si-flow-step">
        <div class="si-flow-no">02</div>
        <h3>팀 생성 또는 가입</h3>
        <p>무소속 사용자는 새로운 클럽을 만들거나 기존 클럽에 가입 신청을 보냅니다.</p>
      </div>
      <div class="si-flow-step">
        <div class="si-flow-no">03</div>
        <h3>매치 신청/확정</h3>
        <p>팀장은 지역과 일정에 맞는 매치를 개설하거나 상대 팀의 매치에 신청합니다.</p>
      </div>
      <div class="si-flow-step">
        <div class="si-flow-no">04</div>
        <h3>기록과 랭킹</h3>
        <p>심판이 경기 결과를 등록하면 개인 스탯, 팀 랭킹, 티어 지표로 연결됩니다.</p>
      </div>
    </div>
  </section>

  <%-- MODULES --%>
  <section class="si-section" id="modules">
    <div class="si-section-head compact">
      <div class="si-section-kicker">04 · FEATURES</div>
      <h2 class="si-section-title">주요 기능</h2>
    </div>

    <div class="si-module-grid">
      <article class="si-module-card">
        <span class="si-module-icon">👥</span>
        <h3>클럽 관리</h3>
        <p>클럽 생성, 가입 신청, 승인/거절, 팀원 관리, 팀 전용 게시판 운영.</p>
      </article>
      <article class="si-module-card">
        <span class="si-module-icon">⚽</span>
        <h3>매치 관리</h3>
        <p>팀간 매치 개설, 신청, 수락, 경기 상태 관리와 구장 정보 확인.</p>
      </article>
      <article class="si-module-card">
        <span class="si-module-icon">📝</span>
        <h3>경기 기록</h3>
        <p>심판의 공식 스코어 입력, 선수별 골·어시스트·경고 기록 관리.</p>
      </article>
      <article class="si-module-card">
        <span class="si-module-icon">🏆</span>
        <h3>랭킹·티어</h3>
        <p>경기 데이터 기반 개인 랭킹, 팀 랭킹, MOM, 매너 점수와 티어 산정.</p>
      </article>
      <article class="si-module-card">
        <span class="si-module-icon">💬</span>
        <h3>커뮤니티·채팅</h3>
        <p>자유게시판, 팀원 모집, 경기 후기, 1:1 채팅으로 사용자 간 연결 강화.</p>
      </article>
      <article class="si-module-card">
        <span class="si-module-icon">📢</span>
        <h3>고객센터</h3>
        <p>공지사항, FAQ, 1:1 문의, 신고와 관리자 답변으로 서비스 운영 지원.</p>
      </article>
    </div>
  </section>

  <%-- CONTACT / CTA --%>
  <section class="si-contact" id="contact">
    <div class="si-contact-left">
      <div class="si-section-kicker">05 · CONTACT</div>
      <h2>궁금한 점이 있나요?</h2>
      <p>
        서비스 이용 중 궁금한 점이나 개선 제안이 있다면 고객센터로 문의해주세요.
        운영팀이 공지사항과 1:1 문의를 통해 빠르게 안내합니다.
      </p>
    </div>
    <div class="si-contact-actions">
      <a class="si-btn si-btn-primary" href="${ctx}/com/notice/list.do">공지사항 보기</a>
      <c:choose>
		  <%-- 비로그인 상태 --%>
		  <c:when test="${empty sessionScope.loginUser and empty sessionScope.user_num}">
		    <a class="si-btn si-btn-ghost"
		       href="${ctx}/users/loginUserForm.do"
		       onclick="alert('로그인 후 이용 가능합니다.');">
		      1:1 문의하기
		    </a>
		  </c:when>
		
		  <%-- 로그인 상태 --%>
		  <c:otherwise>
		    <a class="si-btn si-btn-ghost"
		       href="${ctx}/com/inquiry/inquiryWriteForm.do">
		      1:1 문의하기
		    </a>
		  </c:otherwise>
		</c:choose>
    </div>
  </section>

</div>

<script>
/* =========================================================
   SERVICE INTRO SCROLL REVEAL
   서비스 소개 페이지 스크롤 등장 효과
========================================================= */
(function () {
  var page = document.querySelector('.si-page');
  if (!page) return;

  /*
    JS가 실행된 경우에만 reveal-ready를 붙인다.
    그래서 JS 오류나 구형 브라우저에서도 콘텐츠가 안 사라지지 않음.
  */
  page.classList.add('reveal-ready');

  var targets = document.querySelectorAll(
    '.si-section, .si-contact'
  );

  if (!targets.length) return;

  /*
    IntersectionObserver 미지원 브라우저 대응
  */
  if (!('IntersectionObserver' in window)) {
    for (var i = 0; i < targets.length; i++) {
      targets[i].classList.add('is-visible');
    }
    return;
  }

  var observer = new IntersectionObserver(function (entries, obs) {
    entries.forEach(function (entry) {
      if (entry.isIntersecting) {
        entry.target.classList.add('is-visible');

        /*
          한 번만 등장.
          위아래로 스크롤해도 반복 애니메이션 안 됨.
        */
        obs.unobserve(entry.target);
      }
    });
  }, {
    threshold: 0.16,
    rootMargin: '0px 0px -80px 0px'
  });

  for (var i = 0; i < targets.length; i++) {
    observer.observe(targets[i]);
  }
})();
</script>

<script>
/* =========================================================
   SERVICE INTRO HERO CONSOLE AUTO HIGHLIGHT
   01 → 02 → 03 → 04 순서로 라임 강조 이동
========================================================= */
(function () {
  var consoleBox = document.querySelector('.si-console');
  if (!consoleBox) return;

  var lines = consoleBox.querySelectorAll('.si-feature-line');
  if (!lines.length) return;

  var reduceMotion =
    window.matchMedia &&
    window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /*
    모션 최소화 설정이면 첫 번째만 유지
  */
  if (reduceMotion) {
    lines[0].classList.add('on');
    return;
  }

  var index = 0;
  var timer = null;

  function activateLine(nextIndex) {
    for (var i = 0; i < lines.length; i++) {
      lines[i].classList.remove('on');
    }

    lines[nextIndex].classList.add('on');
    index = nextIndex;
  }

  function startAutoMove() {
    if (timer) return;

    timer = setInterval(function () {
      var nextIndex = (index + 1) % lines.length;
      activateLine(nextIndex);
    }, 1400);
  }

  function stopAutoMove() {
    if (!timer) return;

    clearInterval(timer);
    timer = null;
  }

  /*
    첫 상태 보정
    JSP에 이미 첫 번째 on이 있어도 안전하게 다시 맞춤
  */
  activateLine(0);

  /*
    콘솔이 화면에 보일 때만 움직이게 처리
    페이지 성능도 좋고, 스크롤 내려가면 불필요하게 계속 돌지 않음
  */
  if ('IntersectionObserver' in window) {
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) {
          startAutoMove();
        } else {
          stopAutoMove();
        }
      });
    }, {
      threshold: 0.35
    });

    observer.observe(consoleBox);
  } else {
    startAutoMove();
  }
})();
</script>


<%@ include file="/WEB-INF/views/common/footer.jsp" %>
