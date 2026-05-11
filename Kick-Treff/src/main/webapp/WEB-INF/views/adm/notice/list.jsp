<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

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

  <%-- 검색바 --%>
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
  </div>

  <%-- 리스트 --%>
  <div class="anl-table">
    <%-- 헤더 --%>
   <div class="anl-row anl-row-head">
  <div class="anl-col anl-col-num">NO.</div>
  <div class="anl-col anl-col-status"></div>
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
          <div class="anl-row">
            <div class="anl-col anl-col-num">
             
                  ${n.notice_num}
              
            </div>
	<div class="anl-col anl-col-status"></div>
            <div class="anl-col anl-col-title">
           
              <a class="anl-title-link"
                 href="${ctx}/adm/notice/detail.do?noticeNum=${n.notice_num}">
                <c:out value="${n.title}"/>
              </a>
            </div>

            <div class="anl-col anl-col-date">
              <fmt:formatDate value="${n.created_at}" pattern="yyyy.MM.dd"/>
            </div>

            <div class="anl-col anl-col-views">
            
            </div>

            <div class="anl-col anl-col-action">
              <a class="anl-action-btn edit"
                 href="${ctx}/adm/notice/updateForm.do?notice_num=${n.notice_num}">
                수정
              </a>
              <a class="anl-action-btn delete"
                 href="${ctx}/adm/notice/delete.do?notice_num=${n.notice_num}"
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