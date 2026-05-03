<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  심판 대시보드 사이드바 (REF)
  TODO: 심판 도메인 메뉴 확정되면 보강
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<aside class="kt-sidebar">

  <div class="sb-section">
    <div class="sb-group-title">내 매치</div>
    <a class="sb-item ${activeSide eq 'ref-dashboard' ? 'on' : ''}" href="${ctx}/ref/dashboard">
      <span class="sb-dot"></span>대시보드
    </a>
    <a class="sb-item ${activeSide eq 'ref-assigned' ? 'on' : ''}" href="${ctx}/ref/assigned">
      <span class="sb-dot"></span>배정된 매치
      <c:if test="${not empty assignedCount and assignedCount > 0}">
        <span class="sb-badge">${assignedCount}</span>
      </c:if>
    </a>
    <a class="sb-item ${activeSide eq 'ref-pending' ? 'on' : ''}" href="${ctx}/ref/pending">
      <span class="sb-dot"></span>기록 입력 대기
      <c:if test="${not empty pendingRecordCount and pendingRecordCount > 0}">
        <span class="sb-badge red">${pendingRecordCount}</span>
      </c:if>
    </a>
    <a class="sb-item ${activeSide eq 'ref-completed' ? 'on' : ''}" href="${ctx}/ref/completed">
      <span class="sb-dot"></span>완료된 매치
    </a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">통계</div>
    <a class="sb-item ${activeSide eq 'ref-stats' ? 'on' : ''}" href="${ctx}/ref/stats">
      <span class="sb-dot"></span>내 통계
    </a>
  </div>
  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">고객센터</div>
    <a class="sb-item" href="${ctx}/cs/faq">
      <span class="sb-dot"></span>FAQ
    </a>
    <a class="sb-item" href="${ctx}/cs/inquiry">
      <span class="sb-dot"></span>문의하기
    </a>
  </div>

</aside>
