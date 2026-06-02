<%--
  header.jsp  (알림 드롭다운 수정본)
  변경 사항:
    1. <head> : notification-dropdown.css 추가
    2. 알림 버튼 → .bs-notif-wrap 드롭다운 구조로 교체
    3. </body> 직전 : notification-dropdown.js 추가
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ▶ 사용 가능한 page 변수:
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
<%-- 관리자/심판 계정 또는 관리자/심판 레이아웃에서는 일반 사용자 상단 메뉴 숨김 --%>
<c:set var="loginRole" value="${empty sessionScope.loginUser ? 0 : sessionScope.loginUser.role}" />

<c:set var="isAdminHeader" value="${useSidebar eq 'admin' or loginRole == 9}" />
<c:set var="isRefHeader" value="${useSidebar eq 'ref' or loginRole == 3}" />
<c:set var="hidePublicHeaderMenu" value="${isAdminHeader or isRefHeader}" />

<%-- 로고 클릭 시 일반 메인으로 가지 않도록 Role별 대시보드로 연결 --%>
<c:set var="headerLogoUrl" value="/" />

<c:if test="${isAdminHeader}">
  <c:set var="headerLogoUrl" value="/adm/dashboard.do" />
</c:if>

<c:if test="${isRefHeader}">
  <c:set var="headerLogoUrl" value="/ref/dashboard.do" />
</c:if>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta name="ctx" content="${pageContext.request.contextPath}">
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
<link rel="stylesheet" href="${ctx}/css/JW.css">

<%-- ★ 알림 드롭다운 CSS --%>
<link rel="stylesheet" href="${ctx}/css/notification-dropdown.css">

<%-- 페이지 전용 CSS --%>
<c:if test="${not empty pageCss}">
  <link rel="stylesheet" href="${ctx}/css/pages/${pageCss}">
</c:if>
<c:if test="${not empty pagingCss}">
  <link rel="stylesheet" href="${ctx}/css/pages/${pagingCss}">
</c:if>
<%-- Split-Flap 티커 CSS: pageCss보다 뒤에 둬서 main.css보다 우선 적용 --%>
<link rel="stylesheet" href="${ctx}/css/ticker-flap.css?v=5">
</head>

<body class="${bodyClass}">
<div class="kt-page">

  <%-- ══════════════════ 상단 네비게이션 ══════════════════ --%>
  <header class="bs-navbar">
    <a class="bs-nav-logo" href="${ctx}${headerLogoUrl}">
      <span class="bs-nav-wordmark">KICK<span class="lime">-</span>TREFF</span>
    </a>
    <c:choose>
  <%-- 관리자/심판 화면에서는 일반 사용자 상단 메뉴 제거 --%>
  <c:when test="${hidePublicHeaderMenu}">
    <div class="bs-nav-links bs-nav-links--empty" aria-hidden="true"></div>
  </c:when>

  <%-- 일반 사용자/비로그인 화면에서만 공통 메뉴 노출 --%>
  <c:otherwise>
    <nav class="bs-nav-links">
      <a class="bs-nav-link ${activeNav eq 'home'      ? 'active' : ''}" href="${ctx}/">홈</a>
      <a class="bs-nav-link ${activeNav eq 'about'     ? 'active' : ''}" href="${ctx}/com/about.do">서비스 소개</a>
      <a class="bs-nav-link ${activeNav eq 'match'     ? 'active' : ''}" href="${ctx}/com/match/list.do">매치</a>
      <a class="bs-nav-link ${activeNav eq 'team'      ? 'active' : ''}" href="${ctx}/com/team/list.do">클럽</a>
      <a class="bs-nav-link ${activeNav eq 'rank'      ? 'active' : ''}" href="${ctx}/com/rank/list.do">랭킹</a>
      <a class="bs-nav-link ${activeNav eq 'community' ? 'active' : ''}" href="${ctx}/com/community/list.do">커뮤니티</a>
      <a class="bs-nav-link ${activeNav eq 'cs'        ? 'active' : ''}" href="${ctx}/com/cs/main.do">고객센터</a>
    </nav>
  </c:otherwise>
</c:choose>
    <div class="bs-nav-right">
      <c:choose>
        <c:when test="${not empty sessionScope.loginUser}">

          <%-- ★★★ 알림 드롭다운 ★★★ --%>
          <div class="bs-notif-wrap" id="notifWrap">

            <%-- 트리거 버튼 --%>
         <button class="bs-nav-notif"
        id="notifBtn"
        aria-label="알림"
        aria-haspopup="true"
        aria-expanded="false"
        aria-controls="notifDropdown">
  <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
       stroke="currentColor" stroke-width="1.5"
       stroke-linecap="round" stroke-linejoin="round"
       aria-hidden="true">
    <path d="M6 10a6 6 0 0 1 12 0c0 3.5 1.5 5 1.5 5H4.5S6 13.5 6 10Z"/>
    <path d="M10 18a2 2 0 0 0 4 0"/>
  </svg>
  <span class="notif-badge" id="notifBadge" aria-live="polite"></span>
</button> 

            <%-- 드롭다운 패널 --%>
            <div class="bs-notif-dropdown"
                 id="notifDropdown"
                 role="dialog"
                 aria-label="알림 목록">

              <%-- 헤더 --%>
              <div class="bs-notif-header">
                <span class="bs-notif-title">알림</span>
                <span class="bs-notif-count-badge"
                      id="notifCountBadge"
                      style="display:none;">0</span>
              </div>

              <%-- 알림 목록 (JS로 렌더링) --%>
              <ul class="bs-notif-list" id="notifList">
                <li class="bs-notif-state">불러오는 중...</li>
              </ul>

              <%-- 푸터 --%>
              <div class="bs-notif-footer">
                <button class="bs-notif-read-all" id="notifReadAll" type="button">
                  모두 읽음
                </button>
                <a class="bs-notif-all-link" href="${ctx}/user/notification/list.do">
                  전체보기 →
                </a>
              </div>
            </div>
          </div>
          <%-- ★★★ 알림 드롭다운 끝 ★★★ --%>

          <jsp:include page="/WEB-INF/views/common/profile-menu.jsp" />

        </c:when>
        <c:otherwise>
		  <c:if test="${not hideLoginButton}">
		    <a class="bs-btn bs-btn-outline-white bs-btn-sm" href="${ctx}/users/loginUserForm.do">로그인</a>
		  </c:if>
		
		  <c:if test="${not hideSignupButton}">
		    <a class="bs-btn bs-btn-primary bs-btn-sm" href="${ctx}/users/registerUserForm.do">회원가입</a>
		  </c:if>
		</c:otherwise>
      </c:choose>
    </div>
  </header>

  <%-- ══════════════════ 티커 (사이드바 없는 페이지에서만) ══════════════════ --%>
	<c:if test="${not hasSidebar and ticker ne false}">
	  <%@ include file="/WEB-INF/views/common/ticker-flap.jsp" %>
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
      <main class="kt-main ${mainNarrow eq true ? 'kt-main--narrow' : ''} ${mainClass}">
    </c:otherwise>
  </c:choose>

<%--
  ↓ footer.jsp 또는 </body> 직전에 아래 스크립트 태그 추가
  <script src="${ctx}/js/notification-dropdown.js"></script>
--%>
