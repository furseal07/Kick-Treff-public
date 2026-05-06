<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  ════════════════════════════════════════════════════════════════
   COM-NOTICE-LIST · com/notice/list.jsp
   공지사항 목록 (일반 사용자용)
   URL: /com/notice/list.do

   특징:
     - 사이드바 없음 (풀폭 main)
     - 비로그인도 접근 가능
     - 검색바 + 리스트 + 페이징
     - 상단 고정(pinned) 공지는 별도 강조

   TODO (관리자 도메인 담당자):
     - 상세 페이지 (/com/notice/detail.do?noticeNum=N) 구현 필요
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="공지사항" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss"   value="notice-list.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- 페이지 헤더 --%>
  <div class="pg-header">
    <div class="pg-eyebrow">COM · NOTICE</div>
    <h1 class="pg-title">NOTICE <span class="invert">BOARD</span></h1>
    <p class="pg-desc">KICK-TREFF의 공지사항을 확인하세요. 정책 변경, 시스템 점검, 이벤트 안내 등 중요한 정보가 게시됩니다.</p>
  </div>

  <%-- 검색바 --%>
  <form class="nl-search" method="get" action="${ctx}/com/notice/list.do">
    <select class="nl-search-type" name="searchType">
      <option value="both">제목+내용</option>
      <option value="title">제목</option>
      <option value="content">내용</option>
    </select>
    <input class="nl-search-input" type="text" name="keyword"
           placeholder="검색어를 입력하세요"
           value="${param.keyword}">
    <button type="submit" class="nl-search-btn">
      <span>🔍</span> 검색
    </button>
  </form>

  <%-- 결과 정보 --%>
  <div class="nl-meta">
    <div class="nl-count">
      총 <span class="hl">${totalCount}</span>건
    </div>
    <div class="nl-sort">
      <select class="nl-sort-select" name="sort">
        <option value="latest">최신순</option>
        <option value="views">조회순</option>
      </select>
    </div>
  </div>

  <%-- 리스트 --%>
  <div class="nl-table">
    <%-- 테이블 헤더 --%>
    <div class="nl-row nl-row-head">
      <div class="nl-col nl-col-num">NO.</div>
      <div class="nl-col nl-col-title">제목</div>
      <div class="nl-col nl-col-date">작성일</div>
      <div class="nl-col nl-col-views">조회</div>
    </div>

    <%-- 데이터 --%>
    <c:choose>
      <c:when test="${empty notices}">
        <div class="nl-empty">
          <div class="nl-empty-icon">📢</div>
          <div class="nl-empty-msg">등록된 공지사항이 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <c:forEach var="n" items="${notices}">
          <a class="nl-row ${n.pinned ? 'pinned' : ''}"
             href="${ctx}/com/notice/detail.do?noticeNum=${n.noticeNum}">
            <div class="nl-col nl-col-num">
              <c:choose>
                <c:when test="${n.pinned}">
                  <span class="nl-pin-icon">📌</span>
                </c:when>
                <c:otherwise>
                  ${n.noticeNum}
                </c:otherwise>
              </c:choose>
            </div>
            <div class="nl-col nl-col-title">
              <c:if test="${n.pinned}">
                <span class="nl-pin-tag">공지</span>
              </c:if>
              <span class="nl-title-text"><c:out value="${n.title}"/></span>
            </div>
            <div class="nl-col nl-col-date">
              <fmt:formatDate value="${n.createdAt}" pattern="yyyy.MM.dd"/>
            </div>
            <div class="nl-col nl-col-views">
              <fmt:formatNumber value="${n.viewCount}" pattern="#,###"/>
            </div>
          </a>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>

  <%-- 페이징 --%>
  <div class="nl-pagination">
    <a class="nl-page-btn" href="#" aria-label="이전">‹</a>
    <a class="nl-page-num active" href="#">1</a>
    <a class="nl-page-num" href="#">2</a>
    <a class="nl-page-num" href="#">3</a>
    <a class="nl-page-num" href="#">4</a>
    <a class="nl-page-num" href="#">5</a>
    <a class="nl-page-btn" href="#" aria-label="다음">›</a>
  </div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
