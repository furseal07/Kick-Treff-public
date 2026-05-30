<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  사용자 대시보드 - 채팅 목록 화면

  URL:
  /user/chat/list.do

  Action에서 전달받는 값:
  - chatRooms
  - summary
  - totalCount
  - currentPage
  - totalPage
  - startPage
  - endPage
  - pageNumbers
  - queryBase
  - pUnread
  - pSort
  - pKeyword
  - loginUserNum
--%>

<c:set var="pageTitle" value="채팅 목록" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="chat-list" />
<c:set var="pageCss" value="chat-list.css?v=4" />
<c:set var="hideFooter" value="true" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="chat-page">

    <section class="chat-shell">

        <!-- 왼쪽: 채팅방 목록 -->
        <aside class="chat-inbox">

            <header class="chat-inbox-head">
                <div>
                    <div class="chat-kicker">DIRECT MESSAGE</div>
                    <h1 class="chat-heading">
                        채팅 <span>목록</span>
                    </h1>
                </div>

                <div class="chat-head-summary">
                    <span>
                        방 <strong><c:out value="${summary.totalRoomCount}" /></strong>
                    </span>

                    <c:if test="${summary.unreadMessageCount > 0}">
                        <span class="is-unread">
                            미읽음 <strong><c:out value="${summary.unreadMessageCount}" /></strong>
                        </span>
                    </c:if>
                </div>
            </header>


            <!-- 검색 -->
            <form class="chat-search-bar" method="get" action="${ctx}/user/chat/list.do">
                <input type="hidden" name="unread" value="<c:out value='${pUnread}' />">
                <input type="hidden" name="sort" value="<c:out value='${pSort}' />">

                <input class="chat-search-input"
                       type="text"
                       name="keyword"
                       value="<c:out value='${pKeyword}' />"
                       placeholder="닉네임 또는 메시지 검색">

                <button class="chat-search-btn" type="submit">
                    검색
                </button>
            </form>


            <!-- 필터 -->
            <div class="chat-filter-row">
                <button type="button"
                        class="chat-filter ${empty pUnread ? 'is-active' : ''}"
                        onclick="setChatQuery('unread', '')">
                    전체
                </button>

                <button type="button"
                        class="chat-filter ${pUnread eq 'unread' ? 'is-active' : ''}"
                        onclick="setChatQuery('unread', 'unread')">
                    안 읽음
                </button>

                <button type="button"
                        class="chat-filter ${pSort eq 'latest' ? 'is-active' : ''}"
                        onclick="setChatQuery('sort', 'latest')">
                    최신순
                </button>

                <button type="button"
                        class="chat-filter ${pSort eq 'unread' ? 'is-active' : ''}"
                        onclick="setChatQuery('sort', 'unread')">
                    미읽음순
                </button>

                <button type="button"
                        class="chat-filter ${pSort eq 'name' ? 'is-active' : ''}"
                        onclick="setChatQuery('sort', 'name')">
                    이름순
                </button>

                <a class="chat-reset" href="${ctx}/user/chat/list.do">
                    초기화
                </a>
            </div>


            <!-- 목록 헤더 -->
            <div class="chat-list-head">
                <div>
                    <strong>내 채팅방</strong>
                    <span>
                        조회 결과 <b><c:out value="${totalCount}" /></b>건
                    </span>
                </div>

                <c:if test="${not empty summary.latestTimeLabel}">
                    <em>
                        마지막 활동 <c:out value="${summary.latestTimeLabel}" />
                    </em>
                </c:if>
            </div>


            <!-- 채팅방 목록 -->
            <div class="chat-list-panel">

                <c:choose>

                    <c:when test="${empty chatRooms}">
                        <div class="chat-empty">
                            <div class="chat-empty-icon">💬</div>

                            <div class="chat-empty-title">
                                대화 중인 상대가 없습니다
                            </div>

                            <div class="chat-empty-desc">
                                선수 찾기에서 마음에 드는 회원을 선택하고 1:1 채팅을 시작해보세요.
                            </div>

                            <a class="chat-empty-btn" href="${ctx}/user/player/find.do">
                                선수 찾기
                            </a>
                        </div>
                    </c:when>


                    <c:otherwise>
                        <div class="chat-room-list">

                            <c:forEach var="room" items="${chatRooms}">
                                <a class="chat-room ${room.unread ? 'is-unread' : ''}"
                                   href="${ctx}/user/chat/room.do?chatroomNum=${room.chatroomNum}">

                                    <!-- 프로필 -->
                                    <div class="chat-avatar-wrap">
                                        <c:choose>
                                            <c:when test="${not empty room.partnerProfileImage}">

                                                <c:choose>
                                                    <c:when test="${fn:startsWith(room.partnerProfileImage, 'http://') or fn:startsWith(room.partnerProfileImage, 'https://')}">
                                                        <c:set var="partnerProfileSrc" value="${room.partnerProfileImage}" />
                                                    </c:when>

                                                    <c:when test="${fn:startsWith(room.partnerProfileImage, '/')}">
                                                        <c:set var="partnerProfileSrc" value="${ctx}${room.partnerProfileImage}" />
                                                    </c:when>

                                                    <c:when test="${fn:startsWith(room.partnerProfileImage, 'upload/') or fn:startsWith(room.partnerProfileImage, 'uploads/')}">
                                                        <c:set var="partnerProfileSrc" value="${ctx}/${room.partnerProfileImage}" />
                                                    </c:when>

                                                    <c:otherwise>
                                                        <c:set var="partnerProfileSrc" value="${ctx}/upload/${room.partnerProfileImage}" />
                                                    </c:otherwise>
                                                </c:choose>

                                                <img class="chat-avatar"
                                                     src="${partnerProfileSrc}"
                                                     alt="상대 프로필"
                                                     onerror="this.remove();this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;chat-avatar chat-avatar-default&quot;>👤</div>');">

                                            </c:when>

                                            <c:otherwise>
                                                <div class="chat-avatar chat-avatar-default">
                                                    <c:out value="${room.partnerInitial}" />
                                                </div>
                                            </c:otherwise>
                                        </c:choose>

                                        <c:if test="${room.unread}">
                                            <span class="chat-online-dot"></span>
                                        </c:if>
                                    </div>


                                    <!-- 본문 -->
                                    <div class="chat-room-body">
                                        <div class="chat-partner-line">
                                            <strong class="chat-partner">
                                                <c:out value="${room.partnerNickname}" />
                                            </strong>

                                            <c:if test="${room.partnerStatus == 2}">
                                                <span class="chat-status-badge warn">
                                                    SUSPENDED
                                                </span>
                                            </c:if>

                                            <c:if test="${room.partnerStatus == 3}">
                                                <span class="chat-status-badge muted">
                                                    DELETED
                                                </span>
                                            </c:if>
                                        </div>

                                        <div class="chat-message-preview">
                                            <c:if test="${room.lastSenderNum == loginUserNum and room.hasMessage}">
                                                <span class="chat-me">나</span>
                                            </c:if>

                                            <c:out value="${room.lastMessagePreview}" />
                                        </div>

                                        <c:if test="${not empty room.boardTitle}">
                                            <div class="chat-room-source">
                                                <span></span>
                                                <c:out value="${room.boardTitle}" />
                                            </div>
                                        </c:if>
                                    </div>


                                    <!-- 오른쪽 시간/미읽음 -->
                                    <div class="chat-room-side">
                                        <time class="chat-time">
                                            <c:choose>
                                                <c:when test="${not empty room.lastMessageTimeLabel}">
                                                    <c:out value="${room.lastMessageTimeLabel}" />
                                                </c:when>
                                                <c:otherwise>
                                                    <c:out value="${room.roomDateLabel}" />
                                                </c:otherwise>
                                            </c:choose>
                                        </time>

                                        <c:if test="${room.unread}">
                                            <span class="chat-unread">
                                                <c:out value="${room.unreadCount}" />
                                            </span>
                                        </c:if>
                                    </div>
                                </a>
                            </c:forEach>

                        </div>
                    </c:otherwise>
                </c:choose>

            </div>


            <!-- 페이징 -->
            <c:if test="${totalPage > 1}">
                <div class="chat-paging">

                    <c:if test="${startPage > 1}">
                        <a class="chat-page-btn"
                           href="${ctx}/user/chat/list.do?pageNum=${startPage - 1}&${queryBase}">
                            ‹
                        </a>
                    </c:if>

                    <c:forEach var="p" items="${pageNumbers}">
                        <a class="chat-page-btn ${p == currentPage ? 'is-active' : ''}"
                           href="${ctx}/user/chat/list.do?pageNum=${p}&${queryBase}">
                            <c:out value="${p}" />
                        </a>
                    </c:forEach>

                    <c:if test="${endPage < totalPage}">
                        <a class="chat-page-btn"
                           href="${ctx}/user/chat/list.do?pageNum=${endPage + 1}&${queryBase}">
                            ›
                        </a>
                    </c:if>

                </div>
            </c:if>

        </aside>


        <!-- 오른쪽: 채팅 앱 느낌용 미리보기 패널 -->
        <section class="chat-preview-panel">
            <div class="chat-preview-inner">
                <div class="chat-preview-logo">
                    K<span>T</span>
                </div>

                <h2>채팅방을 선택하세요</h2>

                <p>
                    왼쪽 목록에서 대화 상대를 선택하면 1:1 채팅방으로 이동합니다.
                    최근 메시지와 미읽음 수를 기준으로 대화를 확인할 수 있습니다.
                </p>

                <div class="chat-preview-bubbles">
                    <div class="bubble other">오늘 매치 가능하세요?</div>
                    <div class="bubble mine">네, 시간 맞춰 갈게요.</div>
                    <div class="bubble other">좋습니다. 경기장에서 봐요!</div>
                </div>
            </div>
        </section>

    </section>

</div>


<script>
(function() {
    window.setChatQuery = function(key, value) {
        var params = new URLSearchParams(window.location.search);

        if (value === null || value === undefined || value === '' || value === 'all') {
            params.delete(key);
        } else {
            params.set(key, value);
        }

        // 필터나 정렬이 바뀌면 1페이지부터 다시 조회
        params.delete('pageNum');

        var query = params.toString();

        if (query.length > 0) {
            location.href = '${ctx}/user/chat/list.do?' + query;
        } else {
            location.href = '${ctx}/user/chat/list.do';
        }
    };
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>