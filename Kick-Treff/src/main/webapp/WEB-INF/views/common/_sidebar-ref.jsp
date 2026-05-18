<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<aside class="kt-sidebar">

  <div class="sb-section">
    <div class="sb-group-title">심판 홈</div>

    <a class="sb-item ${activeSide eq 'ref-dashboard' ? 'on' : ''}" href="${ctx}/ref/dashboard.do">
      <span class="sb-dot"></span>대시보드
    </a>

    <a class="sb-item ${activeSide eq 'ref-today' ? 'on' : ''}" href="${ctx}/ref/dashboard.do#today">
      <span class="sb-dot"></span>오늘 기록 대상
    </a>

    <a class="sb-item ${activeSide eq 'ref-pending' ? 'on' : ''}" href="${ctx}/ref/dashboard.do#pending">
      <span class="sb-dot"></span>기록 입력 대기
      <c:if test="${not empty pendingRecordCount and pendingRecordCount > 0}">
        <span class="sb-badge red">${pendingRecordCount}</span>
      </c:if>
    </a>

    <a class="sb-item ${activeSide eq 'ref-upcoming' ? 'on' : ''}" href="${ctx}/ref/dashboard.do#upcoming">
      <span class="sb-dot"></span>이번 주 예정
      <c:if test="${not empty assignedCount and assignedCount > 0}">
        <span class="sb-badge">${assignedCount}</span>
      </c:if>
    </a>

    <a class="sb-item ${activeSide eq 'ref-history' ? 'on' : ''}" href="${ctx}/ref/dashboard.do#history">
      <span class="sb-dot"></span>최근 기록 이력
    </a>
  </div>

  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">구장</div>

    <a class="sb-item ${activeSide eq 'ref-stadiums' ? 'on' : ''}" href="${ctx}/ref/dashboard.do#stadiums">
      <span class="sb-dot"></span>내 소속 구장
    </a>
  </div>

  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">고객센터</div>

    <a class="sb-item" href="${ctx}/com/inquiry/inquiryWriteForm.do">
      <span class="sb-dot"></span>문의하기
    </a>

    <a class="sb-item" href="${ctx}/com/inquiry/inquiryList.do">
      <span class="sb-dot"></span>내 문의 내역
    </a>
  </div>

</aside>