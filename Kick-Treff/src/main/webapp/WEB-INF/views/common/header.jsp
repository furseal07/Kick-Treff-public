<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%--
═══════════════════════════════════════════════════════════════════
  KICK-TREFF · _layout-header.jsp
  모든 페이지 상단 공통 (html / head / body 시작 + nav + ticker)

  사용법:
    <%@ include file="/WEB-INF/views/common/_layout-header.jsp" %>
    ... 페이지 본문 ...
    <%@ include file="/WEB-INF/views/common/_layout-footer.jsp" %>

  페이지에서 다음 변수를 EL/scriptlet로 전달 가능:
    - pageTitle  : 브라우저 탭 제목 (기본: "KICK-TREFF")
    - activeNav  : 현재 메뉴 (home / match / team / rank / community)
    - sessionUser: 로그인 사용자 VO (request.getAttribute 또는 session)
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:if test="${empty pageTitle}"><c:set var="pageTitle" value="KICK-TREFF" /></c:if>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${pageTitle}"/> · KICK-TREFF</title>

<%-- ── 폰트 (Anton / Barlow Condensed / DM Sans / DM Mono) ── --%>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&family=DM+Mono:wght@400;500&display=swap">

<%-- ── 공통 CSS (반드시 이 순서) ── --%>
<link rel="stylesheet" href="${ctx}/css/base.css">
<link rel="stylesheet" href="${ctx}/css/layout.css">
<link rel="stylesheet" href="${ctx}/css/components.css">

<%-- ── 페이지별 CSS (각 JSP에서 pageCss 변수에 경로 지정) ── --%>
<c:if test="${not empty pageCss}">
  <link rel="stylesheet" href="${ctx}/css/pages/${pageCss}">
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
      <a class="bs-nav-link ${activeNav eq 'about'     ? 'active' : ''}" href="${ctx}/about">서비스 소개</a>
      <a class="bs-nav-link ${activeNav eq 'match'     ? 'active' : ''}" href="${ctx}/match">매치</a>
      <a class="bs-nav-link ${activeNav eq 'team'      ? 'active' : ''}" href="${ctx}/team">팀</a>
      <a class="bs-nav-link ${activeNav eq 'rank'      ? 'active' : ''}" href="${ctx}/rank">랭킹</a>
      <a class="bs-nav-link ${activeNav eq 'community' ? 'active' : ''}" href="${ctx}/community">커뮤니티</a>
    </nav>

    <div class="bs-nav-right">
      <c:choose>
        <%-- 로그인 상태 --%>
        <c:when test="${not empty sessionScope.loginUser}">
          <button class="bs-nav-notif" type="button" aria-label="알림">
            🔔<span class="notif-badge"></span>
          </button>
          <a class="bs-nav-avatar" href="${ctx}/mypage" title="마이페이지">
            <c:out value="${fn:substring(sessionScope.loginUser.nickname, 0, 1)}"/>
          </a>
        </c:when>
        <%-- 비로그인 상태 --%>
        <c:otherwise>
          <a class="bs-btn bs-btn-outline-white bs-btn-sm" href="${ctx}/login">로그인</a>
          <a class="bs-btn bs-btn-primary bs-btn-sm"      href="${pageContext.request.contextPath}/users/registerUserForm.do"">회원가입</a>
        </c:otherwise>
      </c:choose>
    </div>
  </header>

  <%-- ══════════════════ 티커 (이번주 MOM·MATCH 결과·명예회원) ══════════════════ --%>
  <%-- 페이지에서 ticker=false 로 설정하면 숨김 --%>
  <c:if test="${ticker ne false}">
    <div class="bs-ticker">
      <div class="bs-ticker-inner">
        <%-- TODO: TickerService에서 List<TickerItem> 가져와 반복 출력 --%>
        <span class="bs-ticker-item">MATCH · 서울FC 3:1 강남UTD</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이번주 MOM · 축구왕최강자 · 서울FC · 득표 12회</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이달의 명예회원 · 매너왕박지성 · 매너점수 38</span>
        <span class="bs-ticker-dot"></span>
        <%-- 무한 루프를 위해 동일 항목 한 번 더 --%>
        <span class="bs-ticker-item">MATCH · 서울FC 3:1 강남UTD</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이번주 MOM · 축구왕최강자 · 서울FC · 득표 12회</span>
        <span class="bs-ticker-dot"></span>
        <span class="bs-ticker-item">이달의 명예회원 · 매너왕박지성 · 매너점수 38</span>
      </div>
    </div>
  </c:if>

  <%-- ══════════════════ 본문 시작 ══════════════════ --%>
  <main class="kt-main ${mainNarrow eq true ? 'kt-main--narrow' : ''}">
