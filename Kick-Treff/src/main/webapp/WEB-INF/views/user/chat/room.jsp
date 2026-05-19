<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  사용자 채팅방 메시지 화면

  URL:
  /user/chat/room.do?chatroomNum=1

  Action에서 전달받는 값:
  - room
  - messages
  - loginUserNum
  - chatroomNum
  - lastChatNum
  - canSend
--%>

<c:set var="pageTitle" value="채팅방" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="chat-list" />
<c:set var="pageCss" value="chat-room.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="chat-room-page">

    <!-- 상단 채팅방 헤더 -->
    <section class="room-header">
        <div class="room-header-left">

            <a class="room-back" href="${ctx}/user/chat/list.do" aria-label="채팅 목록으로 이동">
                ‹
            </a>

            <div class="room-partner-avatar-wrap">
			    <c:choose>
			        <c:when test="${not empty room.partnerProfileImage}">
			
			            <c:choose>
			                <%-- 외부 URL --%>
			                <c:when test="${fn:startsWith(room.partnerProfileImage, 'http://') or fn:startsWith(room.partnerProfileImage, 'https://')}">
			                    <c:set var="roomPartnerProfileSrc" value="${room.partnerProfileImage}" />
			                </c:when>
			
			                <%-- /upload/a.png, /uploads/profile/a.png --%>
			                <c:when test="${fn:startsWith(room.partnerProfileImage, '/')}">
			                    <c:set var="roomPartnerProfileSrc" value="${ctx}${room.partnerProfileImage}" />
			                </c:when>
			
			                <%-- upload/a.png, uploads/profile/a.png --%>
			                <c:when test="${fn:startsWith(room.partnerProfileImage, 'upload/') or fn:startsWith(room.partnerProfileImage, 'uploads/')}">
			                    <c:set var="roomPartnerProfileSrc" value="${ctx}/${room.partnerProfileImage}" />
			                </c:when>
			
			                <%-- 파일명만 있는 경우 --%>
			                <c:otherwise>
			                    <c:set var="roomPartnerProfileSrc" value="${ctx}/upload/${room.partnerProfileImage}" />
			                </c:otherwise>
			            </c:choose>
			
			            <img class="room-partner-avatar"
			                 src="${roomPartnerProfileSrc}"
			                 alt="상대 프로필"
			                 onerror="this.remove();this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;room-partner-avatar room-partner-avatar-default&quot;>👤</div>');">
			
			        </c:when>
			
			        <c:otherwise>
			            <div class="room-partner-avatar room-partner-avatar-default">
			                <c:out value="${room.partnerInitial}" />
			            </div>
			        </c:otherwise>
			    </c:choose>
			
			    <c:if test="${canSend}">
			        <span class="room-online-dot"></span>
			    </c:if>
			</div>

            <div class="room-partner-info">
                <div class="room-eyebrow">
                    1:1 CHAT ROOM
                </div>

                <div class="room-partner-name">
                    <c:out value="${room.partnerNickname}" />

                    <c:choose>
                        <c:when test="${room.partnerStatus == 1}">
                            <span class="room-status-badge active">ACTIVE</span>
                        </c:when>

                        <c:when test="${room.partnerStatus == 2}">
                            <span class="room-status-badge warn">SUSPENDED</span>
                        </c:when>

                        <c:when test="${room.partnerStatus == 3}">
                            <span class="room-status-badge muted">DELETED</span>
                        </c:when>
                    </c:choose>
                </div>

                <div class="room-meta">
                    ROOM #<c:out value="${room.chatroomNum}" />
                    <c:if test="${not empty room.boardTitle}">
                        · <c:out value="${room.boardTitle}" />
                    </c:if>
                </div>
            </div>
        </div>

        <div class="room-header-right">
            <a class="room-header-btn" href="${ctx}/user/chat/list.do">
                목록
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

                                <%-- 상대방 메시지일 때만 프로필 표시 --%>
                                <c:if test="${not msg.mine}">
                                    <div class="msg-avatar-wrap">
									    <c:choose>
									        <c:when test="${not empty msg.senderProfileImage}">
									
									            <c:choose>
									                <%-- 외부 URL --%>
									                <c:when test="${fn:startsWith(msg.senderProfileImage, 'http://') or fn:startsWith(msg.senderProfileImage, 'https://')}">
									                    <c:set var="msgSenderProfileSrc" value="${msg.senderProfileImage}" />
									                </c:when>
									
									                <%-- /upload/a.png, /uploads/profile/a.png --%>
									                <c:when test="${fn:startsWith(msg.senderProfileImage, '/')}">
									                    <c:set var="msgSenderProfileSrc" value="${ctx}${msg.senderProfileImage}" />
									                </c:when>
									
									                <%-- upload/a.png, uploads/profile/a.png --%>
									                <c:when test="${fn:startsWith(msg.senderProfileImage, 'upload/') or fn:startsWith(msg.senderProfileImage, 'uploads/')}">
									                    <c:set var="msgSenderProfileSrc" value="${ctx}/${msg.senderProfileImage}" />
									                </c:when>
									
									                <%-- 파일명만 있는 경우 --%>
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
                                            <span class="msg-read-state">
                                                안읽음
                                            </span>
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


    <!-- 폴링 구현 전 안내용 데이터 -->
    <input type="hidden" id="chatroomNum" value="<c:out value='${chatroomNum}' />">
    <input type="hidden" id="lastChatNum" value="<c:out value='${lastChatNum}' />">
</div>


<script>
(function() {
    var ctx = '${ctx}';

    var messageArea = document.getElementById('messageArea');
    var form = document.getElementById('chatSendForm');
    var input = document.getElementById('messageInput');
    var count = document.getElementById('messageCount');

    var chatroomNumInput = document.getElementById('chatroomNum');
    var lastChatNumInput = document.getElementById('lastChatNum');

    var polling = false;
    var pollTimer = null;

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
            // 폴링 실패는 사용자 흐름을 막지 않는다.
            // 서버 재시작, 세션 만료, 네트워크 끊김 상황에서도 화면은 유지한다.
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

    // 최초 진입 시 최신 메시지 위치로 이동
    scrollToBottom();
    updateCount();
    resizeTextarea();

    if (input) {
        input.addEventListener('input', function() {
            updateCount();
            resizeTextarea();
        });

        input.addEventListener('keydown', function(e) {
            // Enter: 전송
            // Shift + Enter: 줄바꿈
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
                return;
            }
        });
    }

    // 3초마다 새 메시지 조회
    pollTimer = window.setInterval(pollNewMessages, 3000);

    // 사용자가 탭으로 돌아오면 즉시 한 번 조회
    window.addEventListener('focus', function() {
        pollNewMessages();
    });

    // 페이지 이탈 시 타이머 정리
    window.addEventListener('beforeunload', function() {
        if (pollTimer) {
            window.clearInterval(pollTimer);
        }
    });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>