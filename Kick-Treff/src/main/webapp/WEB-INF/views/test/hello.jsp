<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 테스트 페이지: 레이아웃이 잘 적용되는지 확인용 --%>
<c:set var="pageTitle" value="레이아웃 테스트" />
<c:set var="activeNav" value="home" />

<%-- 사용자 대시보드 --%>
<c:set var="useSidebar" value="user" />     <%-- user/ref/admin 셋 중 하나 --%>
<c:set var="activeSide" value="dashboard" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- 페이지 헤더 (큰 제목) --%>
  <div class="pg-header">
    <div class="pg-eyebrow">TEST PAGE · 레이아웃 확인</div>
    <h1 class="pg-title">HELLO <span class="invert">KICK-TREFF</span></h1>
    <p class="pg-desc">레이아웃과 디자인 시스템이 제대로 적용됐는지 확인하는 테스트 페이지입니다.</p>
  </div>

  <%-- 버튼 테스트 --%>
  <div class="section">
    <div class="section-header">
      <span class="section-num">01</span>
      <h2 class="section-title">BUTTONS</h2>
    </div>
    <div class="btn-row">
      <button class="bs-btn bs-btn-primary bs-btn-md">▶ 시작하기</button>
      <button class="bs-btn bs-btn-outline-lime bs-btn-md">매치 찾기</button>
      <button class="bs-btn bs-btn-outline-white bs-btn-md">로그인</button>
      <button class="bs-btn bs-btn-ghost bs-btn-sm">취소</button>
      <button class="bs-btn bs-btn-danger bs-btn-sm">삭제</button>
    </div>
  </div>

  <%-- 배지 테스트 --%>
  <div class="section">
    <div class="section-header">
      <span class="section-num">02</span>
      <h2 class="section-title">BADGES</h2>
    </div>
    <div class="btn-row">
      <span class="bs-badge badge-recruiting"><span class="bs-dot"></span>모집중</span>
      <span class="bs-badge badge-confirmed"><span class="bs-dot"></span>확정</span>
      <span class="bs-badge badge-completed"><span class="bs-dot"></span>종료</span>
      <span class="bs-badge badge-canceled"><span class="bs-dot"></span>취소</span>
    </div>
    <div class="btn-row" style="margin-top:12px;">
      <span class="tier-badge tier-bronze">BRONZE</span>
      <span class="tier-badge tier-silver">SILVER</span>
      <span class="tier-badge tier-gold">GOLD</span>
      <span class="tier-badge tier-platinum">PLATINUM</span>
      <span class="tier-badge tier-diamond">DIAMOND</span>
    </div>
  </div>

  <%-- 통계 카드 테스트 --%>
  <div class="section">
    <div class="section-header">
      <span class="section-num">03</span>
      <h2 class="section-title">STATS</h2>
    </div>
    <div class="stat-grid">
      <div class="stat-card">
        <div class="stat-label">등록 팀</div>
        <div class="stat-value lime">247</div>
      </div>
      <div class="stat-card">
        <div class="stat-label">플레이어</div>
        <div class="stat-value">1,842</div>
      </div>
      <div class="stat-card">
        <div class="stat-label">이번달 경기</div>
        <div class="stat-value lime">86</div>
      </div>
      <div class="stat-card">
        <div class="stat-label">등록 구장</div>
        <div class="stat-value">12</div>
      </div>
    </div>
  </div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
