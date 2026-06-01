<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<aside class="kt-sidebar">

  <div class="sb-section">
    <div class="sb-group-title">심판 홈</div>

    <a class="sb-item ${activeSide eq 'ref-dashboard' ? 'on' : ''}" href="${ctx}/ref/dashboard.do">
      <span class="sb-dot"></span>대시보드
    </a>

    <a class="sb-item ${activeSide eq 'ref-matches' ? 'on' : ''}" href="${ctx}/ref/refMatchesList.do">
 	 <span class="sb-dot"></span>내 경기 목록
	</a>

    <a class="sb-item ${activeSide eq 'ref-pending' ? 'on' : ''}" href="${ctx}/ref/refRecordPendingList.do">
		<span class="sb-dot"></span>기록 입력 대기
		<c:if test="${not empty pendingRecordCount and pendingRecordCount > 0}">
	  	<span class="sb-badge red">${pendingRecordCount}</span>
		</c:if>
	</a>
  </div>

  <div class="sb-divider"></div>

  <div class="sb-section">
    <div class="sb-group-title">구장</div>

    <a class="sb-item ${activeSide eq 'ref-stadiums' ? 'on' : ''}" href="${ctx}/ref/refStadiumList.do">
  	 <span class="sb-dot"></span>내 소속 구장
	</a>
  </div>

</aside>