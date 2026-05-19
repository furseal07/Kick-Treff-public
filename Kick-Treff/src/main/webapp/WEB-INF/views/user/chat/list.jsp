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
<c:set var="pageCss" value="chat-list.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="chat-page">

    <!-- 상단 헤더 영역 -->
    <section class="chat-hero">
        <div class="chat-hero-copy">
            <div class="chat-eyebrow">CHAT</div>
            <h1 class="chat-title">
                채팅 <span>목록</span>
            </h1>
            <p class="chat-desc">
                선수 찾기와 프로필에서 시작한 1:1 대화를 확인합니다.
                최근 메시지, 미읽음 수, 상대 정보를 한눈에 볼 수 있습니다.
            </p>
        </div>

        <div class="chat-hero-stats">
            <div class="chat-stat-card">
                <div class="chat-stat-label">ROOMS</div>
                <div class="chat-stat-value">
                    <c:out value="${summary.totalRoomCount}" />
                </div>
                <div class="chat-stat-desc">전체 채팅방</div>
            </div>

            <div class="chat-stat-card on">
                <div class="chat-stat-label">UNREAD</div>
                <div class="chat-stat-value">
                    <c:out value="${summary.unreadMessageCount}" />
                </div>
                <div class="chat-stat-desc">미읽은 메시지</div>
            </div>

            <div class="chat-stat-card">
                <div class="chat-stat-label">ACTIVE</div>
                <div class="chat-stat-value">
                    <c:out value="${summary.unreadRoomCount}" />
                </div>
                <div class="chat-stat-desc">미확인 채팅방</div>
            </div>
        </div>
    </section>


    <!-- 검색 / 필터 / 정렬 영역 -->
    <section class="chat-toolbar">

        <form class="chat-search" method="get" action="${ctx}/user/chat/list.do">
            <input type="hidden" name="unread" value="<c:out value='${pUnread}' />">
            <input type="hidden" name="sort" value="<c:out value='${pSort}' />">

            <input class="chat-search-input"
                   type="text"
                   name="keyword"
                   value="<c:out value='${pKeyword}' />"
                   placeholder="상대 닉네임, 최근 메시지, 게시글 제목 검색">

            <button class="chat-search-btn" type="submit">
                SEARCH
            </button>
        </form>

        <div class="chat-filter-row">
            <button type="button"
                    class="chat-filter ${empty pUnread ? 'on' : ''}"
                    onclick="setChatQuery('unread', '')">
                전체
            </button>

            <button type="button"
                    class="chat-filter ${pUnread eq 'unread' ? 'on' : ''}"
                    onclick="setChatQuery('unread', 'unread')">
                안 읽음
            </button>

            <span class="chat-filter-sep"></span>

            <button type="button"
                    class="chat-filter ${pSort eq 'latest' ? 'on' : ''}"
                    onclick="setChatQuery('sort', 'latest')">
                최신순
            </button>

            <button type="button"
                    class="chat-filter ${pSort eq 'unread' ? 'on' : ''}"
                    onclick="setChatQuery('sort', 'unread')">
                미읽음순
            </button>

            <button type="button"
                    class="chat-filter ${pSort eq 'name' ? 'on' : ''}"
                    onclick="setChatQuery('sort', 'name')">
                상대명순
            </button>
        </div>
    </section>


    <!-- 채팅방 목록 영역 -->
    <section class="chat-list-panel">

        <div class="chat-panel-head">
            <div>
                <h2 class="chat-panel-title">내 채팅방</h2>
                <p class="chat-panel-desc">
                    조회 결과
                    <strong><c:out value="${totalCount}" /></strong>건

                    <c:if test="${not empty summary.latestTimeLabel}">
                        · 마지막 활동
                        <strong><c:out value="${summary.latestTimeLabel}" /></strong>
                    </c:if>
                </p>
            </div>

            <a class="chat-reset" href="${ctx}/user/chat/list.do">
                필터 초기화
            </a>
        </div>


        <c:choose>

            <%-- 채팅방이 없을 때 --%>
            <c:when test="${empty chatRooms}">
                <div class="chat-empty">
                    <div class="chat-empty-icon">💬</div>

                    <div class="chat-empty-title">
                        대화 중인 상대가 없습니다
                    </div>

                    <div class="chat-empty-desc">
                        선수 찾기에서 대화하고 싶은 회원을 선택한 뒤 1:1 채팅을 시작해보세요.
                    </div>

                    <a class="chat-empty-btn" href="${ctx}/user/player/find.do">
					    선수 찾기
					</a>
                </div>
            </c:when>


            <%-- 채팅방 목록 --%>
            <c:otherwise>
                <div class="chat-room-list">

                    <c:forEach var="room" items="${chatRooms}">
                        <a class="chat-room ${room.unread ? 'unread' : ''}"
                           href="${ctx}/user/chat/room.do?chatroomNum=${room.chatroomNum}">

                            <!-- 프로필 이미지 -->
                            <div class="chat-avatar-wrap">
							    <c:choose>
							        <c:when test="${not empty room.partnerProfileImage}">
							
							            <c:choose>
							                <%-- 외부 URL --%>
							                <c:when test="${fn:startsWith(room.partnerProfileImage, 'http://') or fn:startsWith(room.partnerProfileImage, 'https://')}">
							                    <c:set var="partnerProfileSrc" value="${room.partnerProfileImage}" />
							                </c:when>
							
							                <%-- /upload/a.png, /uploads/profile/a.png --%>
							                <c:when test="${fn:startsWith(room.partnerProfileImage, '/')}">
							                    <c:set var="partnerProfileSrc" value="${ctx}${room.partnerProfileImage}" />
							                </c:when>
							
							                <%-- upload/a.png, uploads/profile/a.png --%>
							                <c:when test="${fn:startsWith(room.partnerProfileImage, 'upload/') or fn:startsWith(room.partnerProfileImage, 'uploads/')}">
							                    <c:set var="partnerProfileSrc" value="${ctx}/${room.partnerProfileImage}" />
							                </c:when>
							
							                <%-- 파일명만 있는 경우 --%>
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
							        <span class="chat-avatar-dot"></span>
							    </c:if>
							</div>


                            <!-- 채팅방 본문 -->
                            <div class="chat-room-body">

                                <div class="chat-room-top">
                                    <div class="chat-partner">
                                        <c:out value="${room.partnerNickname}" />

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

                                    <div class="chat-time">
                                        <c:choose>
                                            <c:when test="${not empty room.lastMessageTimeLabel}">
                                                <c:out value="${room.lastMessageTimeLabel}" />
                                            </c:when>
                                            <c:otherwise>
                                                <c:out value="${room.roomDateLabel}" />
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>


                                <div class="chat-preview">
                                    <c:if test="${room.lastSenderNum == loginUserNum and room.hasMessage}">
                                        <span class="chat-me">나</span>
                                    </c:if>

                                    <c:out value="${room.lastMessagePreview}" />
                                </div>


                                <div class="chat-room-meta">
                                    <span class="chat-meta-pill">
                                        ROOM #<c:out value="${room.chatroomNum}" />
                                    </span>

                                    <c:if test="${not empty room.boardTitle}">
                                        <span class="chat-meta-title">
                                            <c:out value="${room.boardTitle}" />
                                        </span>
                                    </c:if>
                                </div>
                            </div>


                            <!-- 미읽음 표시 -->
                            <div class="chat-room-right">
                                <c:choose>
                                    <c:when test="${room.unread}">
                                        <span class="chat-unread">
                                            <c:out value="${room.unreadCount}" />
                                        </span>
                                        <span class="chat-unread-label">
                                            UNREAD
                                        </span>
                                    </c:when>

                                    <c:otherwise>
                                        <span class="chat-read-label">
                                            READ
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </a>
                    </c:forEach>

                </div>
            </c:otherwise>
        </c:choose>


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
                    <a class="chat-page-btn ${p == currentPage ? 'on' : ''}"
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