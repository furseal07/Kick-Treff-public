<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--로그인된 유저 로그인페이지 안뜨게 하기 --%>
<%
response.setHeader("Cache-Control","no-cache, no-store, must-revalidate");
response.setHeader("Pragma","no-cache");
response.setDateHeader("Expires", 0);

// 이미 로그인된 유저면 서버에서 바로 리다이렉트
if (session.getAttribute("user_num") != null) {
    response.sendRedirect(request.getContextPath() + "/main/main.do");
    return;
}
%>

<%--
  ════════════════════════════════════════════════════════════════
   COM-LOGIN · login.jsp
   로그인 페이지 (URL: /com/loginForm.do, GET)

   레이아웃: 3단 (좌:비주얼 / 중:폼 / 우:특장점)
   폭: 1920px 시안 그대로
   사이드바 없음. 티커 없음 (로그인 페이지 특수 레이아웃)

   ※ 이 페이지는 일반 layout(.kt-page)을 안 쓰고 풀-블리드(full-bleed)로 직접 배치.
     header/footer JSP를 include하지 않음.

   TODO (회원 도메인 담당자):
     - 폼 action을 /com/login.do 로 (LoginAction 새로 만들고 SH.properties 등록)
     - 에러 메시지 처리 (request scope의 errorMsg 같은 키 사용)
     - 세션에 loginUser 저장 후 권한별 리다이렉트
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=1920">
<title>로그인 · KICK-TREFF</title>

<%-- Web Fonts --%>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&family=DM+Mono:wght@400;500&display=swap">
<link rel="stylesheet"
      href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/static/pretendard.min.css">

<%-- 디자인 토큰 (base.css 재활용) --%>
<link rel="stylesheet" href="${ctx}/css/base.css">
<%-- 로그인 전용 (1920 풀-블리드, 자체 nav/ticker/footer 포함) --%>
<link rel="stylesheet" href="${ctx}/css/pages/login.css">
</head>

<body class="login-body">

<%-- ══════════════════ 네비게이션 ══════════════════ --%>
<header class="login-nav">
  <a class="login-nav-logo" href="${ctx}/com/main.do">
    <span class="login-wordmark">KICK<span class="lime">-</span>TREFF</span>
  </a>
  <nav class="login-nav-links">
    <a class="login-nl"     href="${ctx}/com/main.do">홈</a>
    <a class="login-nl"     href="${ctx}/com/about.do">서비스 소개</a>
    <a class="login-nl"     href="${ctx}/com/match/list.do">매치</a>
    <a class="login-nl"     href="${ctx}/com/team/list.do">팀</a>
    <a class="login-nl"     href="${ctx}/com/rank/list.do">랭킹</a>
    <a class="login-nl"     href="${ctx}/com/community/list.do">커뮤니티</a>
  </nav>
  <div class="login-nav-right">
    <a class="login-btn-login on" href="${ctx}/com/loginForm.do">로그인</a>
    <a class="login-btn-join"     href="${ctx}/com/signupForm.do">회원가입</a>
  </div>
</header>

<%-- ══════════════════ 티커 ══════════════════ --%>
<div class="login-ticker-wrap">
  <div class="login-ticker-inner">
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">서울FC 3:1 강남UTD</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이번주 MOM</span><span class="t-val">⚽ 축구왕최강자 · 서울FC · 득표 12회</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이달의 명예회원</span><span class="t-val">★ 매너왕박지성 · 강남UTD · 매너점수 38</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">번개풋살 2:0 독수리FC</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">마포킥킥 1:1 한강FC</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">서울FC 3:1 강남UTD</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이번주 MOM</span><span class="t-val">⚽ 축구왕최강자 · 서울FC · 득표 12회</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이달의 명예회원</span><span class="t-val">★ 매너왕박지성 · 강남UTD · 매너점수 38</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">번개풋살 2:0 독수리FC</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">마포킥킥 1:1 한강FC</span></div>
  </div>
</div>

<%-- ══════════════════ 페이지 본문 (3단) ══════════════════ --%>
<div class="login-page">

  <%-- ─ LEFT: 비주얼 + 통계 ─ --%>
  <div class="left-panel">
    <div class="left-top">
      <div class="left-eyebrow">아마추어 축구·풋살 통합 관리 플랫폼</div>
      <div class="left-title">
        KICK<br>
        <span class="inv">-TREFF</span><br>
        PLATFORM
      </div>
      <p class="left-desc">
        팀 생성부터 매칭, 경기 기록,<br>
        개인 스탯, 랭킹까지.<br>
        아마추어 축구의 모든 것을 하나에서.
      </p>
    </div>
    <div class="left-stats">
      <div class="ls-item">
        <div class="ls-val lime">247</div>
        <div class="ls-label">등록 팀</div>
      </div>
      <div class="ls-item">
        <div class="ls-val">1,842</div>
        <div class="ls-label">플레이어</div>
      </div>
      <div class="ls-item">
        <div class="ls-val">86</div>
        <div class="ls-label">이번달 경기</div>
      </div>
    </div>
  </div>

  <%-- ─ CENTER: 폼 ─ --%>
  <div class="center-panel">
    <div class="form-accent-bar"></div>

    <div class="form-header">
      <div class="form-eyebrow">Welcome Back</div>
      <div class="form-title">로그인</div>
   
    </div>

    <%--
      TODO: 회원 담당자가 action을 /com/login.do 로 바꾸고
             SH.properties 또는 본인 properties에 매핑 등록
    --%>
    <form method="post" action="${ctx}/com/login.do">

      <%-- 에러 메시지 (request scope) --%>
      <c:if test="${not empty errorMsg}">
        <div class="form-global-error">
          ✕ <c:out value="${errorMsg}"/>
        </div>
      </c:if>

      <%-- 아이디 --%>
      <div class="form-group">
        <label class="form-label" for="login_id">아이디</label>
        <div class="input-wrap">
          <input class="form-input" type="text" id="login_id" name="login_id"
                 placeholder="아이디를 입력하세요"
                 maxlength="20" required>
          <span class="input-icon">◎</span>
        </div>
      </div>

      <%-- 비밀번호 --%>
      <div class="form-group">
        <label class="form-label" for="passwd">비밀번호</label>
        <div class="input-wrap">
          <input class="form-input" type="password" id="passwd" name="passwd"
                 placeholder="비밀번호를 입력하세요"
                 maxlength="50" required>
          <span class="input-icon" title="비밀번호 보기">◉</span>
        </div>
      </div>

      <%-- 옵션 --%>
      <div class="form-options">
        <label class="form-check">
          <input type="checkbox" name="remember" value="Y" class="check-input">
          <div class="check-box">
            <span class="check-icon">✓</span>
          </div>
          <span class="check-label">로그인 상태 유지</span>
        </label>
        <a class="form-forgot" href="${ctx}/com/findAccount.do">아이디 · 비밀번호 찾기</a>
      </div>

      <%-- 제출 --%>
      <button type="submit" class="btn-submit">
        ▶ &nbsp;로그인
      </button>

    </form>

    <%-- 구분선 --%>
    <div class="form-divider">
      <div class="divider-line"></div>
      <span class="divider-text">또는</span>
      <div class="divider-line"></div>
    </div>

    <%-- 회원가입 안내 --%>
    <div class="form-register">
      처음 오셨나요? &nbsp;
      <a href="${ctx}/com/signupForm.do">회원가입하기 →</a>
    </div>

    <%-- 하단 링크 --%>
    <div class="form-links">
      <a class="form-link" href="${ctx}/com/about.do">서비스 소개</a>
      <div class="form-link-sep"></div>
      <a class="form-link" href="${ctx}/com/terms.do">이용약관</a>
      <div class="form-link-sep"></div>
      <a class="form-link" href="${ctx}/com/privacy.do">개인정보처리방침</a>
      <div class="form-link-sep"></div>
      <a class="form-link" href="${ctx}/com/cs/faq.do">고객센터</a>
    </div>
  </div>

  <%-- ─ RIGHT: 특장점 ─ --%>
  <div class="right-panel">
    <div class="right-eyebrow">KICK-TREFF와 함께하면</div>

    <div class="feature-list">
      <div class="feature-item highlight">
        <div class="fi-num">01</div>
        <div class="fi-content">
          <div class="fi-title">팀 통합 관리</div>
          <div class="fi-desc">팀 생성부터 팀원 모집, 출석 관리, 전술 게시판까지 클럽 운영의 모든 것을 한 곳에서.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">02</div>
        <div class="fi-content">
          <div class="fi-title">스마트 매칭</div>
          <div class="fi-desc">지역, 티어, 종목 기반 팀간 매칭. 공인 심판이 배정되어 공정한 경기를 보장합니다.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">03</div>
        <div class="fi-content">
          <div class="fi-title">개인 스탯 &amp; 티어</div>
          <div class="fi-desc">골, 어시스트, MOM, 매너 점수를 누적해 Bronze부터 Diamond까지 티어를 쌓아가세요.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">04</div>
        <div class="fi-content">
          <div class="fi-title">공인 심판 경기 기록</div>
          <div class="fi-desc">인증된 REF 계정이 공식 스코어와 기록을 등록해 신뢰할 수 있는 데이터를 제공합니다.</div>
        </div>
      </div>
    </div>

    <div class="right-quote">
      <div class="rq-text">"단톡방과 엑셀로 팀을 관리하던 시대는 끝났다. 이제 KICK-TREFF 하나면 충분합니다."</div>
      <div class="rq-author">— 서울 유나이티드 FC 팀장, 최**</div>
    </div>
  </div>

</div>

</body>
</html>
