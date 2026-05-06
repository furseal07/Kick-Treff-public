<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-NOTICE-LIST · adm/notice/list.jsp
   공지사항 관리 (관리자용)
   URL: /adm/notice/list.do

   특징:
     - 사이드바 있음 (admin)
     - 우상단 [+ 새 공지 작성] 버튼
     - 상태 컬럼 + 액션 컬럼 (수정/삭제)
     - 통계 (전체/게시중/비공개)

   TODO (관리자 도메인 담당자):
     - 작성/수정/삭제 페이지 + Action
     - 상태 토글 기능
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="공지사항 관리" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-notice" />
<c:set var="pageCss"    value="adm-notice-list.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- 페이지 헤더 --%>
  <div class="anl-header">
    <div class="anl-header-left">
      <div class="pg-eyebrow">ADM · NOTICE</div>
      <h1 class="pg-title">NOTICE <span class="invert">MGMT</span></h1>
    </div>
    <div class="anl-header-right">
      <a class="anl-btn-create" href="${ctx}/adm/notice/createForm.do">
        <span class="plus">+</span> 새 공지 작성
      </a>
    </div>
  </div>

  <%-- 상단 통계 (3분할) --%>
  <div class="anl-stats">
    <div class="anl-stat-card">
      <div class="anl-stat-label">전체</div>
      <div class="anl-stat-value">${totalCount}</div>
    </div>
    <div class="anl-stat-card lime">
      <div class="anl-stat-label">게시중</div>
      <div class="anl-stat-value">${publishedCount}</div>
    </div>
    <div class="anl-stat-card muted">
      <div class="anl-stat-label">비공개</div>
      <div class="anl-stat-value">${hiddenCount}</div>
    </div>
  </div>

  <%-- 검색바 + 필터 --%>
  <div class="anl-controls">
    <form class="anl-search" method="get" action="${ctx}/adm/notice/list.do">
      <select class="anl-search-type" name="searchType">
        <option value="both">제목+내용</option>
        <option value="title">제목</option>
        <option value="content">내용</option>
      </select>
      <input class="anl-search-input" type="text" name="keyword"
             placeholder="검색어를 입력하세요"
             value="${param.keyword}">
      <button type="submit" class="anl-search-btn">🔍 검색</button>
    </form>

    <select class="anl-filter-status" name="status">
      <option value="">전체 상태</option>
      <option value="1">게시중만</option>
      <option value="0">비공개만</option>
    </select>
  </div>

  <%-- 리스트 (테이블) --%>
  <div class="anl-table">
    <%-- 헤더 --%>
    <div class="anl-row anl-row-head">
      <div class="anl-col anl-col-num">NO.</div>
      <div class="anl-col anl-col-status">상태</div>
      <div class="anl-col anl-col-title">제목</div>
      <div class="anl-col anl-col-date">작성일</div>
      <div class="anl-col anl-col-views">조회</div>
      <div class="anl-col anl-col-action">관리</div>
    </div>

    <c:choose>
      <c:when test="${empty notices}">
        <div class="anl-empty">
          <div class="anl-empty-icon">📢</div>
          <div class="anl-empty-msg">등록된 공지사항이 없습니다</div>
          <a class="anl-empty-btn" href="${ctx}/adm/notice/createForm.do">+ 첫 공지 작성하기</a>
        </div>
      </c:when>
      <c:otherwise>
        <c:forEach var="n" items="${notices}">
          <div class="anl-row ${n.status == 0 ? 'hidden-row' : ''}">
            <div class="anl-col anl-col-num">
              <c:choose>
                <c:when test="${n.pinned}">
                  <span class="anl-pin-icon">📌</span>
                </c:when>
                <c:otherwise>
                  ${n.noticeNum}
                </c:otherwise>
              </c:choose>
            </div>

            <div class="anl-col anl-col-status">
              <c:choose>
                <c:when test="${n.status == 1}">
                  <span class="anl-status-chip published">게시중</span>
                </c:when>
                <c:otherwise>
                  <span class="anl-status-chip hidden">비공개</span>
                </c:otherwise>
              </c:choose>
            </div>

            <div class="anl-col anl-col-title">
              <c:if test="${n.pinned}">
                <span class="anl-pin-tag">공지</span>
              </c:if>
              <a class="anl-title-link"
                 href="${ctx}/adm/notice/detail.do?noticeNum=${n.noticeNum}">
                <c:out value="${n.title}"/>
              </a>
            </div>

            <div class="anl-col anl-col-date">
              <fmt:formatDate value="${n.createdAt}" pattern="yyyy.MM.dd"/>
            </div>

            <div class="anl-col anl-col-views">
              <fmt:formatNumber value="${n.viewCount}" pattern="#,###"/>
            </div>

            <div class="anl-col anl-col-action">
              <a class="anl-action-btn edit"
                 href="${ctx}/adm/notice/editForm.do?noticeNum=${n.noticeNum}">
                수정
              </a>
              <a class="anl-action-btn delete"
                 href="${ctx}/adm/notice/delete.do?noticeNum=${n.noticeNum}"
                 onclick="return confirm('정말 삭제하시겠습니까?');">
                삭제
              </a>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>

  <%-- 페이징 --%>
  <div class="anl-pagination">
    <a class="anl-page-btn" href="#" aria-label="이전">‹</a>
    <a class="anl-page-num active" href="#">1</a>
    <a class="anl-page-num" href="#">2</a>
    <a class="anl-page-num" href="#">3</a>
    <a class="anl-page-btn" href="#" aria-label="다음">›</a>
  </div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
