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
                            <c:when test="${fn:startsWith(room.partnerProfileImage, '/')}">
                                <img class="room-partner-avatar"
                                     src="${ctx}${room.partnerProfileImage}"
                                     alt="상대 프로필">
                            </c:when>

                            <c:otherwise>
                                <img class="room-partner-avatar"
                                     src="${ctx}/${room.partnerProfileImage}"
                                     alt="상대 프로필">
                            </c:otherwise>
                        </c:choose>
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
                                                    <c:when test="${fn:startsWith(msg.senderProfileImage, '/')}">
                                                        <img class="msg-avatar"
                                                             src="${ctx}${msg.senderProfileImage}"
                                                             alt="상대 프로필">
                                                    </c:when>

                                                    <c:otherwise>
                                                        <img class="msg-avatar"
                                                             src="${ctx}/${msg.senderProfileImage}"
                                                             alt="상대 프로필">
                                                    </c:otherwise>
                                                </c:choose>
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
    var messageArea = document.getElementById('messageArea');
    var form = document.getElementById('chatSendForm');
    var input = document.getElementById('messageInput');
    var count = document.getElementById('messageCount');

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
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>