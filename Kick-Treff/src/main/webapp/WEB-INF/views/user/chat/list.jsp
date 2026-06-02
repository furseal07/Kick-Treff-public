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

<%@ include file="/WEB-INF/views/common/header.jsp" %>
<link rel="stylesheet" href="${ctx}/css/pages/chat-room.css?v=2">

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
                                <a class="chat-room ${room.unread ? 'is-unread' : ''} ${selectedChatroomNum == room.chatroomNum ? 'is-active' : ''}"
   								href="${ctx}/user/chat/list.do?chatroomNum=${room.chatroomNum}">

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


        <!-- 오른쪽: 선택된 채팅방 상세 패널 -->
<section class="chat-preview-panel ${not empty selectedRoom ? 'chat-room-embed-panel' : ''}">

  <c:choose>

    <%-- 선택된 채팅방이 있을 때: 오른쪽에 채팅 상세 표시 --%>
    <c:when test="${not empty selectedRoom}">

      <div class="chat-room-page chat-room-page--embedded">

        <!-- 상단 채팅방 헤더 -->
        <section class="room-header">
          <div class="room-header-left">

            <a class="room-back"
               href="${ctx}/user/chat/list.do"
               aria-label="채팅방 닫기">
              ×
            </a>

            <div class="room-partner-avatar-wrap">
              <c:choose>
                <c:when test="${not empty selectedRoom.partnerProfileImage}">

                  <c:choose>
                    <c:when test="${fn:startsWith(selectedRoom.partnerProfileImage, 'http://') or fn:startsWith(selectedRoom.partnerProfileImage, 'https://')}">
                      <c:set var="selectedPartnerProfileSrc" value="${selectedRoom.partnerProfileImage}" />
                    </c:when>

                    <c:when test="${fn:startsWith(selectedRoom.partnerProfileImage, '/')}">
                      <c:set var="selectedPartnerProfileSrc" value="${ctx}${selectedRoom.partnerProfileImage}" />
                    </c:when>

                    <c:when test="${fn:startsWith(selectedRoom.partnerProfileImage, 'upload/') or fn:startsWith(selectedRoom.partnerProfileImage, 'uploads/')}">
                      <c:set var="selectedPartnerProfileSrc" value="${ctx}/${selectedRoom.partnerProfileImage}" />
                    </c:when>

                    <c:otherwise>
                      <c:set var="selectedPartnerProfileSrc" value="${ctx}/upload/${selectedRoom.partnerProfileImage}" />
                    </c:otherwise>
                  </c:choose>

                  <img class="room-partner-avatar"
                       src="${selectedPartnerProfileSrc}"
                       alt="상대 프로필"
                       onerror="this.remove();this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;room-partner-avatar room-partner-avatar-default&quot;>👤</div>');">
                </c:when>

                <c:otherwise>
                  <div class="room-partner-avatar room-partner-avatar-default">
                    <c:out value="${selectedRoom.partnerInitial}" />
                  </div>
                </c:otherwise>
              </c:choose>

              <c:if test="${canSend}">
                <span class="room-online-dot"></span>
              </c:if>
            </div>

            <div class="room-partner-info">
              <div class="room-eyebrow">1:1 CHAT ROOM</div>

              <div class="room-partner-name">
                <c:out value="${selectedRoom.partnerNickname}" />

                <c:choose>
                  <c:when test="${selectedRoom.partnerStatus == 1}">
                    <span class="room-status-badge active">ACTIVE</span>
                  </c:when>

                  <c:when test="${selectedRoom.partnerStatus == 2}">
                    <span class="room-status-badge warn">SUSPENDED</span>
                  </c:when>

                  <c:when test="${selectedRoom.partnerStatus == 3}">
                    <span class="room-status-badge muted">DELETED</span>
                  </c:when>
                </c:choose>
              </div>

              <div class="room-meta">
                ROOM #<c:out value="${selectedRoom.chatroomNum}" />
                <c:if test="${not empty selectedRoom.boardTitle}">
                  · <c:out value="${selectedRoom.boardTitle}" />
                </c:if>
              </div>
            </div>
          </div>

          <div class="room-header-right">
            <a class="room-header-btn"
               href="${ctx}/user/chat/room.do?chatroomNum=${selectedRoom.chatroomNum}">
              전체화면
            </a>
          </div>
        </section>

        <!-- 상대 상태 안내 -->
        <c:if test="${not canSend}">
          <div class="room-alert">
            <div class="room-alert-icon">!</div>
            <div class="room-alert-body">
              <div class="room-alert-title">대화할 수 없는 상대입니다</div>
              <div class="room-alert-desc">
                상대방이 정지 또는 탈퇴 상태이므로 메시지 전송은 제한됩니다.
                기존 대화 내역은 조회할 수 있습니다.
              </div>
            </div>
          </div>
        </c:if>

        <!-- 메시지 영역 -->
        <section class="room-shell">

          <div class="room-message-area" id="messageArea">
            <c:choose>
              <c:when test="${empty messages}">
                <div class="room-empty">
                  <div class="room-empty-icon">💬</div>
                  <div class="room-empty-title">아직 메시지가 없습니다</div>
                  <div class="room-empty-desc">
                    첫 메시지를 보내 대화를 시작해보세요.
                  </div>
                </div>
              </c:when>

              <c:otherwise>
                <div class="room-message-list">
                  <c:forEach var="msg" items="${messages}">
                    <div class="room-message-row ${msg.mine ? 'mine' : 'partner'}">

                      <c:if test="${not msg.mine}">
                        <div class="msg-avatar-wrap">
                          <c:choose>
                            <c:when test="${not empty msg.senderProfileImage}">
                              <c:choose>
                                <c:when test="${fn:startsWith(msg.senderProfileImage, 'http://') or fn:startsWith(msg.senderProfileImage, 'https://')}">
                                  <c:set var="msgSenderProfileSrc" value="${msg.senderProfileImage}" />
                                </c:when>

                                <c:when test="${fn:startsWith(msg.senderProfileImage, '/')}">
                                  <c:set var="msgSenderProfileSrc" value="${ctx}${msg.senderProfileImage}" />
                                </c:when>

                                <c:when test="${fn:startsWith(msg.senderProfileImage, 'upload/') or fn:startsWith(msg.senderProfileImage, 'uploads/')}">
                                  <c:set var="msgSenderProfileSrc" value="${ctx}/${msg.senderProfileImage}" />
                                </c:when>

                                <c:otherwise>
                                  <c:set var="msgSenderProfileSrc" value="${ctx}/upload/${msg.senderProfileImage}" />
                                </c:otherwise>
                              </c:choose>

                              <img class="msg-avatar"
                                   src="${msgSenderProfileSrc}"
                                   alt="상대 프로필"
                                   onerror="this.remove();this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;msg-avatar msg-avatar-default&quot;>U</div>');">
                            </c:when>

                            <c:otherwise>
                              <div class="msg-avatar msg-avatar-default">
                                <c:out value="${msg.senderInitial}" />
                              </div>
                            </c:otherwise>
                          </c:choose>
                        </div>
                      </c:if>

                      <div class="msg-content">
                        <c:if test="${not msg.mine}">
                          <div class="msg-sender">
                            <c:out value="${msg.senderNickname}" />
                          </div>
                        </c:if>

                        <div class="msg-bubble">
                          <c:out value="${msg.message}" />
                        </div>

                        <div class="msg-meta">
                          <span class="msg-time">
                            <c:out value="${msg.chatTimeLabel}" />
                          </span>

                          <c:if test="${msg.mine and msg.unread}">
                            <span class="msg-read-state">안읽음</span>
                          </c:if>
                        </div>
                      </div>

                    </div>
                  </c:forEach>
                </div>
              </c:otherwise>
            </c:choose>
          </div>

          <!-- 메시지 입력 영역 -->
          <div class="room-input-panel">
            <form id="chatSendForm"
                  class="room-input-form"
                  method="post"
                  action="${ctx}/user/chat/send.do">

              <input type="hidden" name="chatroomNum" value="<c:out value='${chatroomNum}' />">
              <input type="hidden" name="lastChatNum" value="<c:out value='${lastChatNum}' />">

              <div class="room-input-wrap">
                <textarea id="messageInput"
			          class="room-message-input"
			          name="message"
			          maxlength="1000"
			          rows="1"
			          spellcheck="false"
			          autocomplete="off"
			          placeholder="${canSend ? '메시지를 입력하세요. Enter로 전송, Shift+Enter로 줄바꿈' : '메시지를 보낼 수 없습니다.'}"
			          <c:if test="${not canSend}">disabled</c:if>></textarea>

                <div class="room-input-footer">
                  <div class="room-input-hint">
                    텍스트 메시지는 최대 1000자까지 전송할 수 있습니다.
                  </div>

                  <div class="room-char-count">
                    <span id="messageCount">0</span>/1000
                  </div>
                </div>
              </div>

              <button class="room-send-btn"
                      type="submit"
                      <c:if test="${not canSend}">disabled</c:if>>
                SEND
              </button>
            </form>
          </div>
        </section>

        <input type="hidden" id="chatroomNum" value="<c:out value='${chatroomNum}' />">
        <input type="hidden" id="lastChatNum" value="<c:out value='${lastChatNum}' />">

      </div>
    </c:when>

    <%-- 선택된 채팅방이 없을 때: 기존 안내 패널 --%>
    <c:otherwise>
      <div class="chat-preview-inner">
        <div class="chat-preview-logo">
          K<span>T</span>
        </div>

        <h2>채팅방을 선택하세요</h2>

        <p>
          왼쪽 목록에서 대화 상대를 선택하면 오른쪽에서 바로 1:1 채팅을 확인할 수 있습니다.
          최근 메시지와 미읽음 수를 기준으로 대화를 확인할 수 있습니다.
        </p>

        <div class="chat-preview-bubbles">
          <div class="bubble other">오늘 매치 가능하세요?</div>
          <div class="bubble mine">네, 시간 맞춰 갈게요.</div>
          <div class="bubble other">좋습니다. 경기장에서 봐요!</div>
        </div>
      </div>
    </c:otherwise>

  </c:choose>
</section>

    </section>

</div>


<script>
(function() {
    var ctx = '${ctx}';

    window.setChatQuery = function(key, value) {
        var params = new URLSearchParams(window.location.search);

        if (value === null || value === undefined || value === '' || value === 'all') {
            params.delete(key);
        } else {
            params.set(key, value);
        }

        params.delete('pageNum');
        params.delete('chatroomNum');

        var query = params.toString();

        if (query.length > 0) {
            location.href = ctx + '/user/chat/list.do?' + query;
        } else {
            location.href = ctx + '/user/chat/list.do';
        }
    };

    var messageArea = document.getElementById('messageArea');
    var form = document.getElementById('chatSendForm');
    var input = document.getElementById('messageInput');
    var count = document.getElementById('messageCount');

    var chatroomNumInput = document.getElementById('chatroomNum');
    var lastChatNumInput = document.getElementById('lastChatNum');

    var polling = false;
    var pollTimer = null;

    // 선택된 채팅방이 없는 목록 기본 화면이면 여기서 종료
    if (!chatroomNumInput || !lastChatNumInput) {
        return;
    }

    function scrollToBottom() {
        if (!messageArea) {
            return;
        }

        messageArea.scrollTop = messageArea.scrollHeight;
    }

    function updateCount() {
        if (!input || !count) {
            return;
        }

        count.textContent = input.value.length;
    }

    function resizeTextarea() {
        if (!input) {
            return;
        }

        input.style.height = 'auto';

        var nextHeight = input.scrollHeight;

        if (nextHeight > 132) {
            nextHeight = 132;
        }

        input.style.height = nextHeight + 'px';
    }

    function getMessageList() {
        var list = document.querySelector('.room-message-list');

        if (list) {
            return list;
        }

        var empty = document.querySelector('.room-empty');

        if (empty) {
            empty.remove();
        }

        list = document.createElement('div');
        list.className = 'room-message-list';

        if (messageArea) {
            messageArea.appendChild(list);
        }

        return list;
    }

    function normalizeProfileSrc(path) {
        if (!path) {
            return '';
        }

        path = String(path).trim();

        if (path.length === 0) {
            return '';
        }

        if (path.indexOf('http://') === 0 || path.indexOf('https://') === 0) {
            return path;
        }

        if (path.charAt(0) === '/') {
            return ctx + path;
        }

        if (path.indexOf('upload/') === 0 || path.indexOf('uploads/') === 0) {
            return ctx + '/' + path;
        }

        return ctx + '/upload/' + path;
    }

    function appendMessage(msg) {
        var list = getMessageList();

        if (!list || !msg) {
            return;
        }

        var row = document.createElement('div');
        row.className = 'room-message-row ' + (msg.mine ? 'mine' : 'partner');

        if (!msg.mine) {
            var avatarWrap = document.createElement('div');
            avatarWrap.className = 'msg-avatar-wrap';

            if (msg.senderProfileImage) {
                var img = document.createElement('img');
                img.className = 'msg-avatar';
                img.alt = '상대 프로필';
                img.src = normalizeProfileSrc(msg.senderProfileImage);

                img.onerror = function() {
                    var fallback = document.createElement('div');
                    fallback.className = 'msg-avatar msg-avatar-default';
                    fallback.textContent = msg.senderInitial || 'U';

                    if (this.parentElement) {
                        this.parentElement.insertBefore(fallback, this);
                    }

                    this.remove();
                };

                avatarWrap.appendChild(img);
            } else {
                var avatar = document.createElement('div');
                avatar.className = 'msg-avatar msg-avatar-default';
                avatar.textContent = msg.senderInitial || 'U';
                avatarWrap.appendChild(avatar);
            }

            row.appendChild(avatarWrap);
        }

        var content = document.createElement('div');
        content.className = 'msg-content';

        if (!msg.mine) {
            var sender = document.createElement('div');
            sender.className = 'msg-sender';
            sender.textContent = msg.senderNickname || '사용자';
            content.appendChild(sender);
        }

        var bubble = document.createElement('div');
        bubble.className = 'msg-bubble';
        bubble.textContent = msg.message || '';
        content.appendChild(bubble);

        var meta = document.createElement('div');
        meta.className = 'msg-meta';

        var time = document.createElement('span');
        time.className = 'msg-time';
        time.textContent = msg.chatTimeLabel || '';
        meta.appendChild(time);

        if (msg.mine && msg.readCheck === 1) {
            var readState = document.createElement('span');
            readState.className = 'msg-read-state';
            readState.textContent = '안읽음';
            meta.appendChild(readState);
        }

        content.appendChild(meta);
        row.appendChild(content);
        list.appendChild(row);
    }

    function pollNewMessages() {
        if (!chatroomNumInput || !lastChatNumInput || polling) {
            return;
        }

        var chatroomNum = chatroomNumInput.value;
        var lastChatNum = lastChatNumInput.value || '0';

        if (!chatroomNum) {
            return;
        }

        polling = true;

        fetch(ctx + '/user/chat/poll.do?chatroomNum='
                + encodeURIComponent(chatroomNum)
                + '&lastChatNum='
                + encodeURIComponent(lastChatNum),
            {
                method: 'GET',
                cache: 'no-store'
            }
        )
        .then(function(response) {
            return response.json();
        })
        .then(function(data) {
            if (!data || data.result !== 'success') {
                return;
            }

            var messages = data.messages || [];

            if (messages.length > 0) {
                for (var i = 0; i < messages.length; i++) {
                    appendMessage(messages[i]);
                }

                scrollToBottom();
            }

            if (typeof data.lastChatNum !== 'undefined') {
                lastChatNumInput.value = data.lastChatNum;
            }

            updateSidebarChatBadge(data.unreadChatCount);
        })
        .catch(function() {
            // 폴링 실패는 화면 흐름을 막지 않는다.
        })
        .finally(function() {
            polling = false;
        });
    }

    function updateSidebarChatBadge(countValue) {
        if (typeof countValue === 'undefined' || countValue === null) {
            return;
        }

        var countNumber = parseInt(countValue, 10);

        if (isNaN(countNumber)) {
            return;
        }

        var badge = document.querySelector('.sb-item[href$="/user/chat/list.do"] .sb-badge');

        if (!badge) {
            return;
        }

        if (countNumber > 0) {
            badge.textContent = countNumber;
            badge.style.display = 'inline-flex';
        } else {
            badge.textContent = '';
            badge.style.display = 'none';
        }
    }

    scrollToBottom();
    updateCount();
    resizeTextarea();

    if (input) {
        input.addEventListener('input', function() {
            updateCount();
            resizeTextarea();
        });

        input.addEventListener('keydown', function(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();

                if (form) {
                    form.requestSubmit();
                }
            }
        });
    }

    if (form) {
        form.addEventListener('submit', function(e) {
            if (!input) {
                return;
            }

            var message = input.value.trim();

            if (message.length === 0) {
                e.preventDefault();
                alert('메시지를 입력해주세요.');
                input.focus();
                return;
            }

            if (message.length > 1000) {
                e.preventDefault();
                alert('메시지는 최대 1000자까지 입력할 수 있습니다.');
                input.focus();
            }
        });
    }

    pollTimer = window.setInterval(pollNewMessages, 3000);

    window.addEventListener('focus', function() {
        pollNewMessages();
    });

    window.addEventListener('beforeunload', function() {
        if (pollTimer) {
            window.clearInterval(pollTimer);
        }
    });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>