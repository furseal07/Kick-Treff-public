<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  USR-COMU-01 · community/list.jsp
  자유게시판 목록 화면

  추천 URL:  /community/list.do
  추천 View: /WEB-INF/views/community/list.jsp

  컨트롤러 연동 전에는 하드코딩 샘플 행이 출력된다.
  컨트롤러에서 requestScope.postList를 넘기면 동적 목록으로 출력된다.
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="pageTitle" value="커뮤니티" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="currentCategory" value="${empty requestScope.currentCategory ? (empty param.category ? 'all' : param.category) : requestScope.currentCategory}" />
<c:set var="currentSort" value="${empty requestScope.currentSort ? (empty param.sort ? 'latest' : param.sort) : requestScope.currentSort}" />
<c:set var="currentKeyfield" value="${empty requestScope.currentKeyfield ? (empty param.keyfield ? 'title' : param.keyfield) : requestScope.currentKeyfield}" />
<c:set var="currentKeyword" value="${empty requestScope.currentKeyword ? param.keyword : requestScope.currentKeyword}" />
<c:set var="displayCount" value="${empty totalCount ? 0 : totalCount}" />
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/pages/paging-util.css">
<div class="cm-page">
<c:if test="${not empty sessionScope.resultMsg}">
<script>
    alert('${sessionScope.resultMsg}');
</script>
<c:remove var="resultMsg" scope="session"/>
</c:if>
  <%-- LEFT CATEGORY NAV --%>
	<c:set var="commSideClass" value="cm-left" />
	<c:set var="commSidePrefix" value="cm-left" />
	<%@ include file="/WEB-INF/views/common/sidebar_community.jsp" %>

  <%-- MAIN LIST --%>
  <section class="cm-main">

    <div class="cm-topbar">
      <div class="cm-top-left">
        <div class="cm-kicker">BOARD</div>
			<h1 class="cm-title">자유게시판</h1>
        <div class="cm-count">총 <span class="n"><c:out value="${displayCount}" /></span>개의 게시글</div>
      </div>

      <div class="cm-top-actions">
		<form class="cm-sort-form" action="${ctx}/com/community/list.do" method="get">
		  <input type="hidden" name="category" value="${currentCategory}">
		  <input type="hidden" name="keyfield" value="${currentKeyfield}">
		  <input type="hidden" name="keyword" value="${fn:escapeXml(currentKeyword)}">
		
		  <select class="cm-sort" name="sort" onchange="this.form.submit()" aria-label="정렬">
		    <option value="latest"  ${currentSort eq 'latest' ? 'selected' : ''}>최신순</option>
		    <option value="views"   ${currentSort eq 'views' ? 'selected' : ''}>조회수순</option>
		    <option value="comment" ${currentSort eq 'comment' ? 'selected' : ''}>댓글순</option>
		  </select>
		</form>
        <a class="cm-btn-write" href="${ctx}/com/community/writeForm.do">+ 글쓰기</a>
      </div>
    </div>

   <form class="cm-search" action="${ctx}/com/community/list.do" method="get">
  <input type="hidden" name="category" value="${currentCategory}">
  <input type="hidden" name="sort" value="${currentSort}">

  <select class="cm-search-select" name="keyfield" aria-label="검색 범위">
    <option value="title"  ${currentKeyfield eq 'title' ? 'selected' : ''}>제목</option>
    <option value="writer" ${currentKeyfield eq 'writer' ? 'selected' : ''}>작성자</option>
    <option value="all"    ${currentKeyfield eq 'all' ? 'selected' : ''}>제목+작성자</option>
  </select>

  <div class="cm-search-divider"></div>

		<input class="cm-search-input" type="text" name="keyword"
		       value="${fn:escapeXml(currentKeyword)}"
		       placeholder="제목, 작성자 닉네임으로 검색하세요">
	
	  <button class="cm-search-btn" type="submit">🔍 검색</button>
	</form>
	    <div class="cm-tabs" role="tablist" aria-label="게시글 카테고리">
	
	  <a class="cm-tab ${currentCategory eq 'all' ? 'on' : ''}"
	     href="${ctx}/com/community/list.do?category=all&sort=${currentSort}">
	    전체
	  </a>
	
	  <a class="cm-tab ${currentCategory eq '0' ? 'on' : ''}"
	     href="${ctx}/com/community/list.do?category=0&sort=${currentSort}">
	    자유
	  </a>
	
	  <a class="cm-tab ${currentCategory eq '1' ? 'on' : ''}"
	     href="${ctx}/com/community/list.do?category=1&sort=${currentSort}">
	    🙋 팀원 모집
	  </a>
	
	  <a class="cm-tab ${currentCategory eq '2' ? 'on' : ''}"
	     href="${ctx}/com/community/list.do?category=2&sort=${currentSort}">
	    💡 정보
	  </a>
	
	  <a class="cm-tab ${currentCategory eq '3' ? 'on' : ''}"
	     href="${ctx}/com/community/list.do?category=3&sort=${currentSort}">
	    🏆 경기 후기
	  </a>
	
	</div>

    <div class="cm-table-wrap">
      <table class="cm-table">
        <caption class="sr-only">커뮤니티 게시글 목록</caption>
		<thead>
		  <tr>
		    <th class="cm-th-num">번호</th>
		    <th class="cm-th-cat">카테고리</th>
		    <th>제목</th>
		    <th class="cm-th-author">작성자</th>
		    <th class="cm-th-cnt">조회</th>
		    <th class="cm-th-cnt">댓글</th>
		    <th class="cm-th-date">날짜</th>
		  </tr>
		</thead>
		<tbody>
		
		  <%-- 실제 DB 게시글 목록 --%>
		  <c:if test="${not empty postList}">
		    <c:forEach var="post" items="${postList}">
		      <tr class="cm-post-row" data-detail-url="${ctx}/com/community/detail.do?board_num=${post.board_num}">
		
		        <td class="cm-td-num">
		          <span class="cm-post-num">
		            <c:out value="${post.board_num}" />
		          </span>
		        </td>
		
		        <td>
		          <c:choose>
		            <c:when test="${post.category == 0}">
		              <span class="cm-cat cm-cat-free">자유</span>
		            </c:when>
		
		            <c:when test="${post.category == 1}">
		              <span class="cm-cat cm-cat-recruit">팀원 모집</span>
		            </c:when>
		
		            <c:when test="${post.category == 2}">
		              <span class="cm-cat cm-cat-info">정보</span>
		            </c:when>
		
		            <c:when test="${post.category == 3}">
		              <span class="cm-cat cm-cat-review">경기 후기</span>
		            </c:when>
		
		            <c:otherwise>
		              <span class="cm-cat cm-cat-free">자유</span>
		            </c:otherwise>
		          </c:choose>
		        </td>
		
		        <td>
		          <div class="cm-title-cell">
		            <span class="cm-post-title">
		              <c:out value="${post.title}" />
		            </span>
		          </div>
		        </td>
		
		        <td>
		          <div class="cm-author">
		            <span class="cm-author-name">
		              <c:out value="${post.nickname}" />
		            </span>
		          </div>
		        </td>
		
			<td class="cm-cnt"><c:out value="${post.view_count}" /></td>
			<td class="cm-cnt"><c:out value="${post.comment_count}" /></td>
			<td class="cm-date"><fmt:formatDate value="${post.created_at}" pattern="MM.dd" /></td>
		
		      </tr>
		    </c:forEach>
		  </c:if>
		
		  <%-- 데이터 없음 --%>
		  <c:if test="${empty postList}">
		    <tr class="cm-empty-row">
		      <td colspan="7">
		        <div class="cm-board-empty">
		          <div class="cm-board-empty-icon">⚽</div>
		
		          <strong>게시글이 없습니다</strong>
		
		          <p>
		            <c:choose>
		              <c:when test="${not empty param.keyword}">
		                검색 조건에 맞는 게시글이 없습니다.
		              </c:when>
		              <c:otherwise>
		                아직 등록된 게시글이 없습니다. 첫 번째 이야기를 남겨보세요.
		              </c:otherwise>
		            </c:choose>
		          </p>
		
		          <a href="${ctx}/com/community/writeForm.do" class="cm-board-empty-link">
		            글쓰기
		          </a>
		        </div>
		      </td>
		    </tr>
		  </c:if>
		
		</tbody>
      </table>
    </div>

	<c:if test="${not empty pagingHtml and totalCount > 0}">
	  <div class="cm-pager-wrap">
	    ${pagingHtml}
	  </div>
	</c:if>
  </section>

  <%-- RIGHT PANEL --%>
  <aside class="cm-right" aria-label="커뮤니티 부가 정보">
    <a class="cm-write-large" href="${ctx}/com/community/writeForm.do">✏ 글쓰기</a>

    <%-- 인기 게시글 --%>
    <section class="cm-side-block">
      <h2 class="cm-side-title">인기 게시글</h2>

      <c:choose>
        <c:when test="${not empty hotPostList}">
          <div class="cm-hot-list">
            <c:forEach var="hot" items="${hotPostList}" varStatus="st">

              <c:set var="hotCatLabel" value="자유" />
              <c:set var="hotCatClass" value="cm-cat-free" />

              <c:choose>
                <c:when test="${hot.category == 1}">
                  <c:set var="hotCatLabel" value="팀원 모집" />
                  <c:set var="hotCatClass" value="cm-cat-recruit" />
                </c:when>

                <c:when test="${hot.category == 2}">
                  <c:set var="hotCatLabel" value="정보" />
                  <c:set var="hotCatClass" value="cm-cat-info" />
                </c:when>

                <c:when test="${hot.category == 3}">
                  <c:set var="hotCatLabel" value="경기 후기" />
                  <c:set var="hotCatClass" value="cm-cat-review" />
                </c:when>
              </c:choose>

              <a class="cm-hot-item"
                 href="${ctx}/com/community/detail.do?board_num=${hot.board_num}">
                <span class="cm-hot-rank ${st.index lt 3 ? 'top' : ''}">
                  <c:out value="${st.index + 1}" />
                </span>

                <span class="cm-hot-body">
                  <span class="cm-hot-title">
                    <c:out value="${hot.title}" />
                  </span>

                  <span class="cm-hot-meta">
                    <span class="cm-cat ${hotCatClass} mini">
                      <c:out value="${hotCatLabel}" />
                    </span>
                    👁 <fmt:formatNumber value="${hot.view_count}" />
                    · 💬 <fmt:formatNumber value="${hot.comment_count}" />
                  </span>
                </span>
              </a>
            </c:forEach>
          </div>
        </c:when>

        <c:otherwise>
          <div class="cm-side-empty">
            <strong>인기 게시글이 없습니다</strong>
            <span>조회수가 쌓이면 이곳에 표시됩니다.</span>
          </div>
        </c:otherwise>
      </c:choose>
    </section>

    <%-- 팀원 모집 급구 --%>
    <section class="cm-side-block">
      <h2 class="cm-side-title">팀원 모집 급구</h2>

      <c:choose>
        <c:when test="${not empty recruitPostList}">
          <div class="cm-recruit-list">
            <c:forEach var="recruit" items="${recruitPostList}">
              <a class="cm-recruit-item"
                 href="${ctx}/com/community/detail.do?board_num=${recruit.board_num}">
                <span class="cm-recruit-cat">🙋 팀원 모집 · 최신글</span>

                <span class="cm-recruit-title">
                  <c:out value="${recruit.title}" />
                </span>

                <span class="cm-recruit-meta">
                  <c:out value="${recruit.nickname}" />
                  · 👁 <fmt:formatNumber value="${recruit.view_count}" />
                  · 💬 <fmt:formatNumber value="${recruit.comment_count}" />
                </span>
              </a>
            </c:forEach>
          </div>
        </c:when>

        <c:otherwise>
          <div class="cm-side-empty">
            <strong>모집글이 없습니다</strong>
            <span>팀원 모집 글이 등록되면 이곳에 표시됩니다.</span>
          </div>
        </c:otherwise>
      </c:choose>
    </section>
  </aside>
</div>

<script>
(function () {
  var REFRESH_KEY = 'communityListNeedsRefresh';

  document.addEventListener('DOMContentLoaded', function () {
    var rows = document.querySelectorAll('.cm-post-row[data-detail-url]');

    rows.forEach(function (row) {
      row.addEventListener('click', function () {
        sessionStorage.setItem(REFRESH_KEY, 'Y');
        location.href = row.getAttribute('data-detail-url');
      });
    });

    /*
     * 오른쪽 인기 게시글/팀원 모집 패널의 상세 링크도 감지
     */
    document.addEventListener('click', function (event) {
      var link = event.target.closest('a[href*="/com/community/detail.do"]');

      if (link) {
        sessionStorage.setItem(REFRESH_KEY, 'Y');
      }
    });
  });

  /*
   * 상세 페이지에 들어갔다가 브라우저 뒤로가기를 누르면
   * bfcache/뒤로가기 캐시로 인해 조회수 이전 값이 보일 수 있으므로 강제 갱신
   */
  window.addEventListener('pageshow', function (event) {
    var navType = '';

    if (window.performance && performance.getEntriesByType) {
      var entries = performance.getEntriesByType('navigation');

      if (entries && entries.length > 0) {
        navType = entries[0].type;
      }
    }

    if (event.persisted || (navType === 'back_forward' && sessionStorage.getItem(REFRESH_KEY) === 'Y')) {
      sessionStorage.removeItem(REFRESH_KEY);
      location.reload();
      return;
    }

    if (navType !== 'back_forward') {
      sessionStorage.removeItem(REFRESH_KEY);
    }
  });
})();
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
