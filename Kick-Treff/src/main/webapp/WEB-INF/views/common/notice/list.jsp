<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
 
<c:set var="pageTitle" value="공지사항" />
<c:set var="activeNav" value="cs" />
<c:set var="pageCss" value="notice-list.css" />


<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="currentSearchType" value="${empty param.searchType ? 'both' : param.searchType}" />
<c:set var="displayCount" value="${empty totalCount ? (empty notices ? 0 : fn:length(notices)) : totalCount}" />
 
<div class="nl-page">

	<c:set var="commSideClass" value="nl-left" />
	<c:set var="commSidePrefix" value="nl-left" />
	<c:set var="commActive" value="notice" />
	<c:set var="noticeMenuCount" value="${displayCount}" />
	<%@ include file="/WEB-INF/views/common/sidebar_community.jsp" %>

  <section class="nl-main">

    <div class="nl-topbar">
      <div class="nl-top-left">
        <div class="nl-kicker">NOTICE</div>
        <h1 class="nl-title">공지사항</h1>
        <div class="nl-count">
          총 <span class="n"><c:out value="${displayCount}" /></span>개의 공지사항
        </div>
      </div>
    </div>

	<div class="nl-hero nl-hero-simple">
	  <div>
	    <p class="nl-hero-desc nl-hero-desc-main">
	      서비스 이용에 필요한 주요 공지사항을 확인하세요.
	    </p>
	  </div>
	  <div class="nl-hero-mark">📢</div>
	</div>

    <form class="nl-search" method="get" action="${ctx}/com/notice/list.do">
      <select class="nl-search-type" name="searchType">
        <option value="both" ${currentSearchType eq 'both' ? 'selected' : ''}>제목+내용</option>
        <option value="title" ${currentSearchType eq 'title' ? 'selected' : ''}>제목</option>
        <option value="content" ${currentSearchType eq 'content' ? 'selected' : ''}>내용</option>
      </select>
      <input class="nl-search-input" type="text" name="keyword"
             placeholder="검색어를 입력하세요"
             value="${fn:escapeXml(param.keyword)}">
      <button type="submit" class="nl-search-btn">🔍 검색</button>
    </form>

    <div class="nl-table-wrap">
      <table class="nl-table">
        <caption class="sr-only">공지사항 목록</caption>
        <thead>
          <tr>
            <th class="nl-th-num">번호</th>
            <th>제목</th>
            <th class="nl-th-views">조회수</th>
            <th class="nl-th-date">작성일</th>
          </tr>
        </thead>

        <tbody>
          <c:if test="${not empty notices}">
            <c:forEach var="n" items="${notices}">
              <tr onclick="location.href='${ctx}/com/notice/detail.do?notice_num=${n.notice_num}'">
                <td class="nl-td-num">
                  <span class="nl-num">
                    <c:out value="${n.notice_num}" />
                  </span>
                </td>

                <td>
				  <div class="nl-title-cell">
				    <span class="nl-notice-title">
				      <c:out value="${n.title}" />
				    </span>
				  </div>
				</td>
				
				<td class="nl-views">
				  <span class="nl-view-badge">
				    <span class="nl-view-icon">👁</span>
				    <fmt:formatNumber value="${n.viewCount}" pattern="#,##0" />
				  </span>
				</td>
				
				<td class="nl-date">
				  <c:out value="${n.created_at}" />
				</td>
              </tr>
            </c:forEach>
          </c:if>

          <c:if test="${empty notices}">
            <tr>
				<td colspan="4" class="nl-empty">
				  등록된 공지사항이 없습니다.
				</td>
            </tr>
          </c:if>
        </tbody>
      </table>
    </div>
  <%-- 페이징 --%>
 <div class="anl-pagination">
  ${page}
</div>
    <c:if test="${not empty pagingHtml}">
      <div class="nl-pager-wrap">${pagingHtml}</div>
    </c:if>

  </section>
</div>
<script>
window.addEventListener('pageshow', function (event) {
  var navEntries = performance.getEntriesByType
    ? performance.getEntriesByType('navigation')
    : [];

  var navType = navEntries.length > 0 ? navEntries[0].type : '';

  var isBackForward =
    event.persisted ||
    navType === 'back_forward' ||
    (performance.navigation && performance.navigation.type === 2);

  if (isBackForward) {
    window.location.reload();
  }
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>