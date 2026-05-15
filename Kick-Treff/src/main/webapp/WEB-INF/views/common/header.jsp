<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  KICK-TREFF · header.jsp (v2)

  ▶ 페이지에서 설정 가능한 변수:
    - pageTitle  : 브라우저 탭 제목
    - activeNav  : 상단 네비 메뉴 (home/about/match/team/rank/community)
    - ticker     : 티커 표시 여부 (true/false, 기본 true)
    - useSidebar : 'user' | 'ref' | 'admin'  (안 쓰면 사이드바 없음)
    - activeSide : 사이드바 내 활성 메뉴 키
    - mainNarrow : true 이면 본문 폭 720px (폼용)
    - pageCss    : 페이지 전용 CSS 파일명

  ▶ 레이아웃 분기:
    useSidebar 값 있으면     → nav + (sidebar + main)
    useSidebar 없으면         → nav + ticker(옵션) + 풀폭 main
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:if test="${empty pageTitle}"><c:set var="pageTitle" value="KICK-TREFF" /></c:if>

<c:set var="hasSidebar" value="${not empty useSidebar}" />
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${pageTitle}"/> · KICK-TREFF</title>

<%-- Web Fonts --%>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&family=DM+Mono:wght@400;500&display=swap">
<link rel="stylesheet"
      href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/static/pretendard.min.css">

<%-- 공통 CSS --%>
<link rel="stylesheet" href="${ctx}/css/base.css">
<link rel="stylesheet" href="${ctx}/css/layout.css">
<link rel="stylesheet" href="${ctx}/css/components.css">

<%-- 페이지 전용 CSS --%>
<c:if test="${not empty pageCss}">
  <link rel="stylesheet" href="${ctx}/css/pages/${pageCss}">
</c:if>
<c:if test="${not empty pagingCss}">
  <link rel="stylesheet" href="${ctx}/css/pages/${pagingCss}">
</c:if>
</head>

<body>
<div class="kt-page">

  <%-- ══════════════════ 상단 네비게이션 ══════════════════ --%>
  <header class="bs-navbar">
    <a class="bs-nav-logo" href="${ctx}/">
      <span class="bs-nav-wordmark">KICK<span class="lime">-</span>TREFF</span>
    </a>
    <nav class="bs-nav-links">
      <a class="bs-nav-link ${activeNav eq 'home'      ? 'active' : ''}" href="${ctx}/">홈</a>
      <a class="bs-nav-link ${activeNav eq 'about'     ? 'active' : ''}" href="${ctx}/com/about.do">서비스 소개</a>
      <a class="bs-nav-link ${activeNav eq 'match'     ? 'active' : ''}" href="${ctx}/com/match/list.do">매치</a>
      <a class="bs-nav-link ${activeNav eq 'team'      ? 'active' : ''}" href="${ctx}/com/team/list.do">클럽</a>
      <a class="bs-nav-link ${activeNav eq 'rank'      ? 'active' : ''}" href="${ctx}/com/rank/list.do">랭킹</a>
      <a class="bs-nav-link ${activeNav eq 'community' ? 'active' : ''}" href="${ctx}/com/community/list.do">커뮤니티</a>
    </nav>
    <div class="bs-nav-right">
      <c:choose>
        <c:when test="${not empty sessionScope.loginUser}">
          <a class="bs-nav-notif" href="${ctx}/notifications" aria-label="알림">
            🔔<span class="notif-badge"></span>
          </a>
          <%-- 로그인 시 "내 대시보드" 빠른 진입 (네비 우측에 작은 버튼) --%>
          <a class="bs-btn bs-btn-outline-lime bs-btn-xs" href="${ctx}/user/dashboard.do">내 대시보드</a>
          <a class="bs-btn bs-btn-outline-red bs-btn-xs" href="${ctx}/user/logout.do" onclick="alert('정상적으로 로그아웃 되었습니다.');">로그아웃</a>

          <%--<c:if test="${not empty sessionScope.loginUser.tierLabel}">
             <span class="tier-badge tier-${fn:toLowerCase(sessionScope.loginUser.tierLabel)}">
              ${sessionScope.loginUser.tierLabel} 
            </span> 
          </c:if>
          <a class="bs-nav-avatar" href="${ctx}/mypage" title="마이페이지">
            </span>
          </c:if> --%>
          
          <%--원래있던 마이페이지를 로그아웃으로 변경 --%>
          <a class="bs-nav-avatar" href="${ctx}/users/logoutUser.do" title="로그아웃">
			⏻
          </a>
        </c:when>
        <c:otherwise>
          <a class="bs-btn bs-btn-outline-white bs-btn-sm" href="${ctx}/users/loginUserForm.do">로그인</a>
        
          <a class="bs-btn bs-btn-primary bs-btn-sm"   href="${ctx}/users/registerUserForm.do">회원가입</a>
        </c:otherwise>
      </c:choose>
    </div>
  </header>

  <%-- ══════════════════ 티커 (사이드바 없는 페이지에서만) ══════════════════ --%>
  <c:if test="${not hasSidebar and ticker ne false}">
    <div class="bs-ticker">
      <div class="bs-ticker-inner">
        <span class="bs-ticker-item">MATCH · 서울FC 3:1 강남UTD</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이번주 MOM · 축구왕최강자 · 서울FC · 득표 12회</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이달의 명예회원 · 매너왕박지성 · 매너점수 38</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">MATCH · 서울FC 3:1 강남UTD</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이번주 MOM · 축구왕최강자 · 서울FC · 득표 12회</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이달의 명예회원 · 매너왕박지성 · 매너점수 38</span>
      </div>
    </div>
  </c:if>

  <%-- ══════════════════ 본문 영역 분기 ══════════════════ --%>
  <c:choose>
    <%-- 사이드바 있는 페이지 --%>
    <c:when test="${hasSidebar}">
      <div class="kt-shell">
        <c:choose>
          <c:when test="${useSidebar eq 'user'}">
            <%@ include file="/WEB-INF/views/common/_sidebar-user.jsp" %>
          </c:when>
          <c:when test="${useSidebar eq 'ref'}">
            <%@ include file="/WEB-INF/views/common/_sidebar-ref.jsp" %>
          </c:when>
          <c:when test="${useSidebar eq 'admin'}">
            <%@ include file="/WEB-INF/views/common/_sidebar-admin.jsp" %>
          </c:when>
        </c:choose>
        <main class="kt-shell-main">
    </c:when>
    <%-- 풀폭 페이지 --%>
    <c:otherwise>
      <main class="kt-main ${mainNarrow eq true ? 'kt-main--narrow' : ''}">
    </c:otherwise>
  </c:choose>
