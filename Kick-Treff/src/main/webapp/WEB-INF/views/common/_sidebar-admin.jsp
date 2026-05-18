<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  관리자 대시보드 사이드바 (ADM)
  TODO: 관리자 도메인 담당이 메뉴 확정 후 보강
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<aside class="kt-sidebar">

  <div class="sb-section">
    <div class="sb-group-title">관리자 홈</div>
    <a class="sb-item ${activeSide eq 'adm-dashboard' ? 'on' : ''}" href="${ctx}/adm/dashboard.do">
      <span class="sb-dot"></span>대시보드
    </a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">회원 관리</div>
    <a class="sb-item ${activeSide eq 'adm-users'      ? 'on' : ''}" href="${ctx}/adm/user/list.do">
      <span class="sb-dot"></span>회원 목록
    </a>
    <a class="sb-item ${activeSide eq 'adm-suspended'  ? 'on' : ''}" href="${ctx}/adm/user/list.do?status=2">
      <span class="sb-dot"></span>정지된 회원
    </a>
    <a class="sb-item ${activeSide eq 'adm-referees' ? 'on' : ''}" href="${ctx}/adm/referee/list.do">
	  <span class="sb-dot"></span>심판 계정
	</a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">신고 / 문의</div>
    <a class="sb-item ${activeSide eq 'adm-reports'  ? 'on' : ''}" href="${ctx}/adm/report/list.do?status=1">
      <span class="sb-dot"></span>신고 처리
      <c:if test="${not empty pendingReportCount and pendingReportCount > 0}">
        <span class="sb-badge red">${pendingReportCount}</span>
      </c:if>
    </a>
    <a class="sb-item ${activeSide eq 'adm-inquiry'  ? 'on' : ''}" href="${ctx}/adm/inquiryList.do">
      <span class="sb-dot"></span>문의 답변
      <c:if test="${not empty pendingInquiryCount and pendingInquiryCount > 0}">
        <span class="sb-badge">${pendingInquiryCount}</span>
      </c:if>
    </a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">콘텐츠</div>
    <a class="sb-item ${activeSide eq 'adm-notice'    ? 'on' : ''}" href="${ctx}/adm/notice/list.do">
      <span class="sb-dot"></span>공지사항
    </a>
    <a class="sb-item ${activeSide eq 'adm-stadiums'  ? 'on' : ''}" href="${ctx}/adm/stadium/list.do">
      <span class="sb-dot"></span>구장 관리
    </a>
    <a class="sb-item ${activeSide eq 'adm-points'    ? 'on' : ''}" href="${ctx}/adm/dashboard.do#quick">
      <span class="sb-dot"></span>포인트 아이템
    </a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">통계</div>
    <a class="sb-item ${activeSide eq 'adm-stats' ? 'on' : ''}" href="${ctx}/adm/dashboard.do#stats">
      <span class="sb-dot"></span>전체 통계
    </a>
  </div>

</aside>
