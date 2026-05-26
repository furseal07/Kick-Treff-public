<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="내가 쓴 게시글" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community.css?v=2" />
<c:set var="ticker" value="false" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<link rel="stylesheet" href="${ctx}/css/pages/paging-util.css">

<c:set var="currentBoardType" value="${empty boardType ? 'all' : boardType}" />
<c:set var="currentKeyword" value="${empty keyword ? '' : keyword}" />

<div class="cm-page cm-page-my-posts">

  <c:set var="commSideClass" value="cm-left" />
  <c:set var="commSidePrefix" value="cm-left" />
  <c:set var="commActive" value="myPosts" />
  <%@ include file="/WEB-INF/views/common/sidebar_community.jsp" %>

  <section class="cm-main">

    <div class="cm-topbar">
      <div class="cm-top-left">
        <div class="cm-kicker">MY POSTS</div>
        <h1 class="cm-title">내가 쓴 게시글</h1>
        <div class="cm-count">
          총 <span class="n"><fmt:formatNumber value="${myPostCount}" pattern="#,###" /></span>개의 게시글
        </div>
      </div>

      <div class="cm-top-actions">
        <a class="cm-btn-write" href="${ctx}/com/community/writeForm.do">+ 글쓰기</a>
      </div>
    </div>

    <div class="cm-my-summary">
      <div>
        <strong>작성한 자유게시판 글과 클럽 게시판 글을 한 번에 확인합니다.</strong>
        <span>글 제목을 클릭하면 해당 게시글 상세 페이지로 이동합니다.</span>
      </div>
    </div>

    <form class="cm-search" action="${ctx}/com/community/myPosts.do" method="get">
      <input type="hidden" name="boardType" value="${currentBoardType}">

      <select class="cm-search-select" aria-label="검색 범위" disabled>
        <option>제목</option>
      </select>

      <div class="cm-search-divider"></div>

      <input class="cm-search-input"
             type="text"
             name="keyword"
             value="${fn:escapeXml(currentKeyword)}"
             placeholder="내가 작성한 게시글 제목으로 검색하세요">

      <button class="cm-search-btn" type="submit">🔍 검색</button>
    </form>

    <div class="cm-tabs" role="tablist" aria-label="내 게시글 구분">
      <a class="cm-tab ${currentBoardType eq 'all' ? 'on' : ''}"
         href="${ctx}/com/community/myPosts.do?boardType=all">
        전체
      </a>

      <a class="cm-tab ${currentBoardType eq 'community' ? 'on' : ''}"
         href="${ctx}/com/community/myPosts.do?boardType=community">
        자유게시판
      </a>

      <a class="cm-tab ${currentBoardType eq 'team' ? 'on' : ''}"
         href="${ctx}/com/community/myPosts.do?boardType=team">
        클럽 게시판
      </a>
    </div>

    <div class="cm-table-wrap">
      <table class="cm-table cm-my-table">
        <caption class="sr-only">내가 쓴 게시글 목록</caption>

        <thead>
          <tr>
            <th class="cm-th-num">번호</th>
            <th class="cm-th-type">구분</th>
            <th class="cm-th-cat">카테고리</th>
            <th>제목</th>
            <th class="cm-th-cnt">조회</th>
            <th class="cm-th-cnt">댓글</th>
            <th class="cm-th-date">작성일</th>
          </tr>
        </thead>

        <tbody>
          <c:choose>
            <c:when test="${empty myPostList}">
              <tr class="cm-empty-row">
                <td colspan="7">
                  <div class="cm-my-empty">
                    <div class="cm-my-empty-icon">📝</div>
                    <div class="cm-my-empty-title">작성한 게시글이 없습니다</div>
                    <div class="cm-my-empty-desc">
                      커뮤니티에서 첫 번째 글을 작성해보세요.
                    </div>
                    <a class="cm-my-empty-link" href="${ctx}/com/community/writeForm.do">
                      글쓰기 →
                    </a>
                  </div>
                </td>
              </tr>
            </c:when>

            <c:otherwise>
              <c:forEach var="post" items="${myPostList}">
                <tr onclick="location.href='${ctx}${post.detailPath}'">
                  <td class="cm-td-num">
                    <span class="cm-post-num">
                      <c:out value="${post.boardNum}" />
                    </span>
                  </td>

                  <td>
                    <span class="cm-cat ${post.boardTypeCssClass}">
                      <c:out value="${post.boardTypeLabel}" />
                    </span>
                  </td>

                  <td>
                    <span class="cm-cat ${post.categoryCssClass}">
                      <c:out value="${post.categoryLabel}" />
                    </span>
                  </td>

                  <td>
                    <div class="cm-title-cell cm-title-cell-col">
                      <span class="cm-post-title">
                        <c:out value="${post.title}" />
                      </span>

                      <c:if test="${not empty post.preview}">
                        <span class="cm-post-preview">
                          <c:out value="${post.preview}" />
                        </span>
                      </c:if>

                      <c:if test="${post.teamPost and not empty post.clubName}">
                        <span class="cm-post-club">
                          CLUB · <c:out value="${post.clubName}" />
                        </span>
                      </c:if>
                    </div>
                  </td>

                  <td class="cm-cnt">
                    <fmt:formatNumber value="${post.viewCount}" pattern="#,###" />
                  </td>

                  <td class="cm-cnt hi">
                    <fmt:formatNumber value="${post.commentCount}" pattern="#,###" />
                  </td>

                  <td class="cm-date">
                    <fmt:formatDate value="${post.createdAt}" pattern="yyyy.MM.dd" />
                  </td>
                </tr>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </tbody>
      </table>
    </div>

    <c:if test="${not empty pagingHtml}">
      <div class="cm-pager-wrap">
        ${pagingHtml}
      </div>
    </c:if>

  </section>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>