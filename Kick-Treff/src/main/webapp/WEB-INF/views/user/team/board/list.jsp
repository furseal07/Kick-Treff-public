<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
═══════════════════════════════════════════════════════════════════
  USR-TEAM-07.01 · 클럽 게시판 목록 화면

  URL:
  - /user/team/board/list.do

  Action에서 전달하는 request attributes:
  - clubNum
  - clubName
  - memberRole
  - isLeader
  - currentCategory
  - keyfield
  - keyword
  - totalCount
  - boardList
  - countAll
  - countFree
  - countNotice
  - countTactic
  - pagingHtml

  카테고리:
  - 0 = 전체
  - 1 = 자유
  - 2 = 공지사항
  - 3 = 전술토론

  삭제 정책:
  - 팀 게시판은 물리 삭제
  - list.jsp에서는 status 조건/표시 없음
═══════════════════════════════════════════════════════════════════
--%>

<c:set var="pageTitle"  value="클럽 게시판" />
<c:set var="activeNav"  value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="club-board" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<link rel="stylesheet" href="${ctx}/css/pages/club-board.css">

<c:if test="${empty currentCategory}">
    <c:set var="currentCategory" value="2" />
</c:if>

<c:if test="${empty keyfield}">
    <c:set var="keyfield" value="title" />
</c:if>

<c:set var="writeCategory" value="${currentCategory}" />
<c:if test="${currentCategory eq 0 or (currentCategory eq 2 and not isLeader)}">
    <c:set var="writeCategory" value="1" />
</c:if>

<div class="tb-page">

    <%-- 상단 히어로 --%>
    <section class="tb-hero">
        <div class="tb-kicker">TEAM · BOARD</div>

        <div class="tb-title-row">
            <div>
                <h1 class="tb-title">클럽 게시판</h1>
                <div class="tb-subtitle">
                    <c:out value="${clubName}" /> 팀 전용 게시판입니다.
                </div>
            </div>

            <div class="tb-hero-actions">
                <a class="tb-btn tb-btn-ghost"
                   href="${ctx}/user/team/detail.do?club_num=${clubNum}">
                    ← 클럽 상세
                </a>

                <a class="tb-btn tb-btn-primary"
                   href="${ctx}/user/team/board/writeForm.do?club_num=${clubNum}&category=${writeCategory}">
                    + 글쓰기
                </a>
            </div>
        </div>
    </section>

    <div class="tb-layout">

        <%-- 왼쪽 카테고리 영역 --%>
        <aside class="tb-side">

            <section class="tb-card tb-side-card">
                <div class="tb-side-label">MY CLUB</div>
                <div class="tb-club-name">
                    <c:out value="${clubName}" />
                </div>
                <div class="tb-club-meta">
                    클럽 번호 #<c:out value="${clubNum}" />
                </div>

                <c:choose>
                    <c:when test="${isLeader}">
                        <span class="tb-role-badge tb-role-leader">LEADER · 팀장</span>
                    </c:when>
                    <c:otherwise>
                        <span class="tb-role-badge tb-role-member">MEMBER · 팀원</span>
                    </c:otherwise>
                </c:choose>
            </section>

            <section class="tb-card tb-side-card">
                <div class="tb-side-label">CATEGORY</div>

                <nav class="tb-category-list" aria-label="팀 게시판 카테고리">
                    <a class="tb-category-item ${currentCategory eq 0 ? 'on' : ''}"
                       href="${ctx}/user/team/board/list.do?club_num=${clubNum}&category=0">
                        <span class="tb-category-left">
                            <span>📋</span>
                            <span>전체</span>
                        </span>
                        <span class="tb-category-count">
                            <c:out value="${countAll}" />
                        </span>
                    </a>

                    <a class="tb-category-item ${currentCategory eq 2 ? 'on' : ''}"
                       href="${ctx}/user/team/board/list.do?club_num=${clubNum}&category=2">
                        <span class="tb-category-left">
                            <span>📢</span>
                            <span>공지사항</span>
                        </span>
                        <span class="tb-category-count">
                            <c:out value="${countNotice}" />
                        </span>
                    </a>

                    <a class="tb-category-item ${currentCategory eq 3 ? 'on' : ''}"
                       href="${ctx}/user/team/board/list.do?club_num=${clubNum}&category=3">
                        <span class="tb-category-left">
                            <span>🧠</span>
                            <span>전술토론</span>
                        </span>
                        <span class="tb-category-count">
                            <c:out value="${countTactic}" />
                        </span>
                    </a>

                    <a class="tb-category-item ${currentCategory eq 1 ? 'on' : ''}"
                       href="${ctx}/user/team/board/list.do?club_num=${clubNum}&category=1">
                        <span class="tb-category-left">
                            <span>💬</span>
                            <span>자유</span>
                        </span>
                        <span class="tb-category-count">
                            <c:out value="${countFree}" />
                        </span>
                    </a>
                </nav>
            </section>

            <div class="tb-help">
                <strong>공지사항</strong>은 팀장만 작성할 수 있습니다.<br>
                일반 팀원은 전술토론과 자유 게시글을 작성할 수 있습니다.
            </div>
        </aside>

        <%-- 오른쪽 메인 목록 영역 --%>
        <main class="tb-main">

            <%-- 검색/요약 --%>
            <section class="tb-card tb-toolbar">
                <div class="tb-toolbar-top">
                    <div class="tb-result-text">
                        총 <strong><c:out value="${totalCount}" /></strong>개의 게시글
                    </div>

                    <c:if test="${currentCategory eq 2 and not isLeader}">
                        <div class="tb-result-text">
                            일반 팀원은 공지사항 작성이 불가합니다. 자유 글쓰기로 이동합니다.
                        </div>
                    </c:if>
                </div>

                <form class="tb-search"
                      action="${ctx}/user/team/board/list.do"
                      method="get">
                    <input type="hidden" name="club_num" value="${clubNum}">
                    <input type="hidden" name="category" value="${currentCategory}">

                    <select class="tb-select" name="keyfield" aria-label="검색 범위">
                        <option value="title"   ${keyfield eq 'title' ? 'selected' : ''}>제목</option>
                        <option value="content" ${keyfield eq 'content' ? 'selected' : ''}>본문</option>
                        <option value="writer"  ${keyfield eq 'writer' ? 'selected' : ''}>작성자</option>
                        <option value="all"     ${keyfield eq 'all' ? 'selected' : ''}>전체</option>
                    </select>

                    <input class="tb-input"
                           type="text"
                           name="keyword"
                           value="${fn:escapeXml(keyword)}"
                           placeholder="검색어를 입력하세요">

                    <button class="tb-search-btn" type="submit">
                        검색
                    </button>
                </form>
            </section>

            <%-- 게시글 목록 --%>
            <section class="tb-card tb-table-wrap">
                <table class="tb-table">
                    <caption style="position:absolute;left:-9999px;">
                        클럽 게시판 게시글 목록
                    </caption>

                    <thead>
                        <tr>
                            <th class="tb-th-num">번호</th>
                            <th class="tb-th-cat">카테고리</th>
                            <th>제목</th>
                            <th class="tb-th-writer">작성자</th>
                            <th class="tb-th-view">조회</th>
                            <th class="tb-th-comment">댓글</th>
                            <th class="tb-th-date">작성일</th>
                        </tr>
                    </thead>

                    <tbody>
                        <c:choose>
                            <c:when test="${not empty boardList}">
                                <c:forEach var="board" items="${boardList}">
                                    <tr onclick="markClubBoardListNeedRefresh(); location.href='${ctx}/user/team/board/detail.do?club_num=${clubNum}&board_num=${board.boardNum}'">
                                        <td class="tb-td-center">
                                            <span class="tb-num">
                                                <c:out value="${board.boardNum}" />
                                            </span>
                                        </td>

                                        <td>
                                            <c:choose>
                                                <c:when test="${board.category eq 2}">
                                                    <span class="tb-badge tb-badge-notice">공지</span>
                                                </c:when>
                                                <c:when test="${board.category eq 3}">
                                                    <span class="tb-badge tb-badge-tactic">전술</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="tb-badge tb-badge-free">자유</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <td>
                                            <a class="tb-title-link"
											   href="${ctx}/user/team/board/detail.do?club_num=${clubNum}&board_num=${board.boardNum}"
											   onclick="event.stopPropagation(); markClubBoardListNeedRefresh();">
                                                <c:if test="${board.category eq 2}">
                                                    <span class="tb-notice-mark">●</span>
                                                </c:if>

                                                <span class="tb-title-text">
                                                    <c:out value="${board.title}" />
                                                </span>

                                                <c:if test="${board.commentCount gt 0}">
                                                    <span class="tb-comment-mini">
                                                        [<c:out value="${board.commentCount}" />]
                                                    </span>
                                                </c:if>
                                            </a>
                                        </td>

                                        <td>
                                            <div class="tb-writer">
                                                <c:out value="${board.nickname}" />
                                            </div>
                                        </td>

                                        <td class="tb-td-center">
                                            <c:out value="${board.viewCount}" />
                                        </td>

                                        <td class="tb-td-center">
                                            <c:out value="${board.commentCount}" />
                                        </td>

                                        <td class="tb-td-center">
                                            <span class="tb-date">
                                                <fmt:formatDate value="${board.createdAt}" pattern="yyyy.MM.dd" />
                                            </span>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>

                            <c:otherwise>
                                <tr>
                                    <td colspan="7">
                                        <div class="tb-empty">
                                            <div class="tb-empty-icon">⚽</div>
                                            <div class="tb-empty-title">게시글이 없습니다</div>
                                            <div class="tb-empty-desc">
                                                이 카테고리에 등록된 글이 없습니다. 첫 게시글을 작성해보세요.
                                            </div>

                                            <a class="tb-btn tb-btn-primary"
                                               href="${ctx}/user/team/board/writeForm.do?club_num=${clubNum}&category=${writeCategory}">
                                                + 글쓰기
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>

                <c:if test="${not empty pagingHtml}">
                    <div class="tb-paging">
                        ${pagingHtml}
                    </div>
                </c:if>
            </section>

        </main>
    </div>
</div>

<script>
/* =========================================================
   Club Board List Refresh
   - 상세 진입 후 브라우저 뒤로가기로 목록 복귀 시
     BFCache에 남아 있는 예전 조회수 대신 최신 목록을 다시 조회
========================================================= */
(function() {
    var REFRESH_KEY = 'clubBoardListNeedRefresh';

    window.markClubBoardListNeedRefresh = function() {
        try {
            sessionStorage.setItem(REFRESH_KEY, 'Y');
        } catch (e) {
            // sessionStorage 사용 불가 환경에서는 무시
        }
    };

    window.addEventListener('pageshow', function(event) {
        var needRefresh = false;

        try {
            needRefresh = sessionStorage.getItem(REFRESH_KEY) === 'Y';
        } catch (e) {
            needRefresh = false;
        }

        /*
         * event.persisted = 브라우저 뒤로가기 캐시에서 복원된 경우
         * needRefresh = 게시글 상세로 들어간 뒤 다시 목록으로 돌아온 경우
         */
        if (event.persisted || needRefresh) {
            try {
                sessionStorage.removeItem(REFRESH_KEY);
            } catch (e) {}

            location.reload();
        }
    });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>