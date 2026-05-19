<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
═══════════════════════════════════════════════════════════════════
  USR-TEAM-07.03 / 07.05 / 07.06 / 07.07
  클럽 게시판 상세/댓글 화면

  URL:
  - /user/team/board/detail.do

  Action에서 전달하는 request attributes:
  - board
  - commentList
  - loginUserNum
  - clubNum
  - clubName
  - memberRole
  - isLeader
  - isWriter
  - currentCategory
  - listUrl
  - updateUrl
  - deleteUrl
  - commentWriteUrl
  - commentDeleteUrl
  - reportPostUrl

  삭제 정책:
  - 팀 게시판 게시글: 물리 삭제
  - 팀 게시판 댓글: 물리 삭제
  - status 사용 안 함

  댓글:
  - 단일 레벨
  - 본인 댓글만 삭제 가능
═══════════════════════════════════════════════════════════════════
--%>

<c:set var="pageTitle"  value="게시글 상세" />
<c:set var="activeNav"  value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="club-info" />
<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<link rel="stylesheet" href="${ctx}/css/pages/club-board.css">

<div class="tbd-page">

    <section class="tbd-hero">
        <div class="tbd-kicker">
            USR · TEAM · BOARD
        </div>

        <h1 class="tbd-hero-title">
            게시글 상세
        </h1>

        <div class="tbd-hero-subtitle">
            <c:out value="${clubName}" /> 팀 게시글 상세입니다.
        </div>
    </section>

    <%-- 게시글 본문 카드 --%>
    <article class="tbd-card tbd-post-card">

        <header class="tbd-post-head">

            <div class="tbd-meta-top">
                <div>
                    <c:choose>
                        <c:when test="${board.category eq 2}">
                            <span class="tbd-badge tbd-badge-notice">공지사항</span>
                        </c:when>
                        <c:when test="${board.category eq 3}">
                            <span class="tbd-badge tbd-badge-tactic">전술토론</span>
                        </c:when>
                        <c:otherwise>
                            <span class="tbd-badge tbd-badge-free">자유</span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="tbd-post-actions">
                    <a class="tbd-btn tbd-btn-ghost tbd-btn-sm"
                       href="${listUrl}">
                        목록
                    </a>

                    <a class="tbd-btn tbd-btn-report tbd-btn-sm"
                       href="${reportPostUrl}">
                        신고
                    </a>

                    <c:if test="${isWriter}">
                        <a class="tbd-btn tbd-btn-outline tbd-btn-sm"
                           href="${updateUrl}">
                            수정
                        </a>

                        <form action="${deleteUrl}"
                              method="post"
                              style="display:inline;"
                              onsubmit="return confirm('정말 이 게시글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                            <input type="hidden" name="club_num" value="${clubNum}">
                            <input type="hidden" name="board_num" value="${board.boardNum}">
                            <button type="submit" class="tbd-btn tbd-btn-danger tbd-btn-sm">
                                삭제
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>

            <h2 class="tbd-title">
                <c:out value="${board.title}" />
            </h2>

            <div class="tbd-author-row">
                <div class="tbd-author">
                    <div class="tbd-avatar">
					    <c:choose>
					        <c:when test="${not empty board.profileImage}">
					
					            <c:choose>
					                <%-- 외부 URL --%>
					                <c:when test="${fn:startsWith(board.profileImage, 'http://') or fn:startsWith(board.profileImage, 'https://')}">
					                    <c:set var="boardProfileSrc" value="${board.profileImage}" />
					                </c:when>
					
					                <%-- /upload/a.png, /uploads/profile/a.png --%>
					                <c:when test="${fn:startsWith(board.profileImage, '/')}">
					                    <c:set var="boardProfileSrc" value="${ctx}${board.profileImage}" />
					                </c:when>
					
					                <%-- upload/a.png, uploads/profile/a.png --%>
					                <c:when test="${fn:startsWith(board.profileImage, 'upload/') or fn:startsWith(board.profileImage, 'uploads/')}">
					                    <c:set var="boardProfileSrc" value="${ctx}/${board.profileImage}" />
					                </c:when>
					
					                <%-- a.png 파일명만 있는 경우 --%>
					                <c:otherwise>
					                    <c:set var="boardProfileSrc" value="${ctx}/upload/${board.profileImage}" />
					                </c:otherwise>
					            </c:choose>
					
					            <img src="${boardProfileSrc}" alt="작성자 프로필"
					                 onerror="this.remove();this.parentElement.textContent='👤';">
					
					        </c:when>
					        <c:otherwise>
					            <c:out value="${fn:substring(board.nickname, 0, 1)}" />
					        </c:otherwise>
					    </c:choose>
					</div>

                    <div class="tbd-author-info">
                        <div class="tbd-author-name">
                            <c:out value="${board.nickname}" />
                        </div>
                        <div class="tbd-author-sub">
                            USER #<c:out value="${board.userNum}" />
                        </div>
                    </div>
                </div>

                <div class="tbd-stat-list">
                    <span class="tbd-stat">
                        작성일
                        <fmt:formatDate value="${board.createdAt}" pattern="yyyy.MM.dd" />
                    </span>

                    <c:if test="${not empty board.updatedAt}">
                        <span class="tbd-stat">
                            수정일
                            <fmt:formatDate value="${board.updatedAt}" pattern="yyyy.MM.dd" />
                        </span>
                    </c:if>

                    <span class="tbd-stat">
                        조회 <c:out value="${board.viewCount}" />
                    </span>

                    <span class="tbd-stat">
                        댓글 <c:out value="${board.commentCount}" />
                    </span>
                </div>
            </div>
        </header>

        <section class="tbd-post-body">
            <div class="tbd-content"><c:out value="${board.content}" /></div>

            <c:if test="${not empty board.image1 or not empty board.image2 or not empty board.image3}">
                <div class="tbd-images">

                    <c:if test="${not empty board.image1}">
                        <a class="tbd-image-link"
                           href="${ctx}/upload/${fn:escapeXml(board.image1)}"
                           target="_blank"
                           rel="noopener">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image1)}" alt="첨부 이미지 1">
                            <div class="tbd-image-caption">
                                <c:out value="${board.image1}" />
                            </div>
                        </a>
                    </c:if>

                    <c:if test="${not empty board.image2}">
                        <a class="tbd-image-link"
                           href="${ctx}/upload/${fn:escapeXml(board.image2)}"
                           target="_blank"
                           rel="noopener">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image2)}" alt="첨부 이미지 2">
                            <div class="tbd-image-caption">
                                <c:out value="${board.image2}" />
                            </div>
                        </a>
                    </c:if>

                    <c:if test="${not empty board.image3}">
                        <a class="tbd-image-link"
                           href="${ctx}/upload/${fn:escapeXml(board.image3)}"
                           target="_blank"
                           rel="noopener">
                            <img src="${ctx}/upload/${fn:escapeXml(board.image3)}" alt="첨부 이미지 3">
                            <div class="tbd-image-caption">
                                <c:out value="${board.image3}" />
                            </div>
                        </a>
                    </c:if>

                </div>
            </c:if>
        </section>

        <footer class="tbd-bottom-actions">
            <div class="tbd-bottom-left">
                <a class="tbd-btn tbd-btn-ghost"
                   href="${listUrl}">
                    ← 목록으로
                </a>
            </div>

            <div class="tbd-bottom-right">
                <a class="tbd-btn tbd-btn-report"
                   href="${reportPostUrl}">
                    부적절한 글 신고
                </a>

                <c:if test="${isWriter}">
                    <a class="tbd-btn tbd-btn-outline"
                       href="${updateUrl}">
                        수정하기
                    </a>

                    <form action="${deleteUrl}"
                          method="post"
                          style="display:inline;"
                          onsubmit="return confirm('정말 이 게시글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                        <input type="hidden" name="club_num" value="${clubNum}">
                        <input type="hidden" name="board_num" value="${board.boardNum}">
                        <button type="submit" class="tbd-btn tbd-btn-danger">
                            삭제하기
                        </button>
                    </form>
                </c:if>
            </div>
        </footer>
    </article>

    <%-- 댓글 카드 --%>
    <section class="tbd-card tbd-comment-card">

        <div class="tbd-section-title-row">
            <h3 class="tbd-section-title">
                댓글
            </h3>

            <div class="tbd-comment-count">
                <c:choose>
                    <c:when test="${not empty commentList}">
                        ${fn:length(commentList)} comments
                    </c:when>
                    <c:otherwise>
                        0 comments
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <%-- 댓글 작성 --%>
        <form id="commentForm"
              class="tbd-comment-form"
              action="${commentWriteUrl}"
              method="post">

            <input type="hidden" name="club_num" value="${clubNum}">
            <input type="hidden" name="board_num" value="${board.boardNum}">

            <textarea id="commentContent"
                      class="tbd-textarea"
                      name="content"
                      maxlength="500"
                      placeholder="댓글을 입력하세요. 최대 500자"></textarea>

            <div class="tbd-comment-form-bottom">
                <div class="tbd-hint">
                    대댓글은 지원하지 않습니다.
                    <span id="commentCounter" class="tbd-counter">0 / 500</span>
                </div>

                <button type="submit" class="tbd-btn tbd-btn-accent">
                    댓글 등록
                </button>
            </div>
        </form>

        <%-- 댓글 목록 --%>
        <c:choose>
            <c:when test="${not empty commentList}">
                <div class="tbd-comment-list">
                    <c:forEach var="comment" items="${commentList}">
                        <div class="tbd-comment">

                            <div class="tbd-avatar">
							    <c:choose>
							        <c:when test="${not empty comment.profileImage}">
							
							            <c:choose>
							                <%-- 외부 URL --%>
							                <c:when test="${fn:startsWith(comment.profileImage, 'http://') or fn:startsWith(comment.profileImage, 'https://')}">
							                    <c:set var="commentProfileSrc" value="${comment.profileImage}" />
							                </c:when>
							
							                <%-- /upload/a.png, /uploads/profile/a.png --%>
							                <c:when test="${fn:startsWith(comment.profileImage, '/')}">
							                    <c:set var="commentProfileSrc" value="${ctx}${comment.profileImage}" />
							                </c:when>
							
							                <%-- upload/a.png, uploads/profile/a.png --%>
							                <c:when test="${fn:startsWith(comment.profileImage, 'upload/') or fn:startsWith(comment.profileImage, 'uploads/')}">
							                    <c:set var="commentProfileSrc" value="${ctx}/${comment.profileImage}" />
							                </c:when>
							
							                <%-- a.png 파일명만 있는 경우 --%>
							                <c:otherwise>
							                    <c:set var="commentProfileSrc" value="${ctx}/upload/${comment.profileImage}" />
							                </c:otherwise>
							            </c:choose>
							
							            <img src="${commentProfileSrc}" alt="댓글 작성자 프로필"
							                 onerror="this.remove();this.parentElement.textContent='👤';">
							
							        </c:when>
							        <c:otherwise>
							            <c:out value="${fn:substring(comment.nickname, 0, 1)}" />
							        </c:otherwise>
							    </c:choose>
							</div>

                            <div class="tbd-comment-main">
                                <div class="tbd-comment-head">
                                    <div>
                                        <div class="tbd-comment-name">
                                            <c:out value="${comment.nickname}" />
                                        </div>

                                        <div class="tbd-comment-date">
                                            <fmt:formatDate value="${comment.createdAt}" pattern="yyyy.MM.dd HH:mm" />
                                            <c:if test="${not empty comment.updatedAt}">
                                                · 수정됨
                                            </c:if>
                                        </div>
                                    </div>

                                    <div class="tbd-comment-actions">
                                        <c:if test="${comment.userNum ne loginUserNum}">
                                            <a class="tbd-btn tbd-btn-report tbd-btn-sm"
                                               href="${ctx}/user/cs/report/writeForm.do?target_type=2&target_id=${comment.commentNum}">
                                                신고
                                            </a>
                                        </c:if>

                                        <c:if test="${comment.userNum eq loginUserNum}">
                                            <form action="${commentDeleteUrl}"
                                                  method="post"
                                                  style="display:inline;"
                                                  onsubmit="return confirm('댓글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                                                <input type="hidden" name="club_num" value="${clubNum}">
                                                <input type="hidden" name="board_num" value="${board.boardNum}">
                                                <input type="hidden" name="comment_num" value="${comment.commentNum}">
                                                <button type="submit" class="tbd-btn tbd-btn-danger tbd-btn-sm">
                                                    삭제
                                                </button>
                                            </form>
                                        </c:if>
                                    </div>
                                </div>

                                <div class="tbd-comment-content"><c:out value="${comment.content}" /></div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>

            <c:otherwise>
                <div class="tbd-empty">
                    <div class="tbd-empty-icon">💬</div>
                    <div class="tbd-empty-title">아직 댓글이 없습니다</div>
                    <div class="tbd-empty-desc">
                        첫 댓글을 남겨 팀원들과 의견을 나눠보세요.
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <div class="tbd-info-card">
        신고 버튼은 고객센터 신고 기능과 연결되는 진입점입니다.
        실제 신고 접수 Action은 다음 고도화 단계에서 연결하면 됩니다.
    </div>

</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
    const commentForm = document.getElementById('commentForm');
    const commentContent = document.getElementById('commentContent');
    const commentCounter = document.getElementById('commentCounter');
    const MAX_COMMENT = 500;

    function updateCommentCounter() {
        if (!commentContent || !commentCounter) {
            return;
        }

        const length = commentContent.value.length;
        commentCounter.textContent = length + ' / ' + MAX_COMMENT;

        if (length > MAX_COMMENT) {
            commentCounter.classList.add('over');
        } else {
            commentCounter.classList.remove('over');
        }
    }

    if (commentContent) {
        updateCommentCounter();

        commentContent.addEventListener('input', function () {
            updateCommentCounter();
        });
    }

    if (commentForm) {
        commentForm.addEventListener('submit', function (event) {
            const content = commentContent.value.trim();

            if (content.length === 0) {
                alert('댓글 내용을 입력하세요.');
                commentContent.focus();
                event.preventDefault();
                return;
            }

            if (content.length > MAX_COMMENT) {
                alert('댓글은 최대 500자까지 입력할 수 있습니다.');
                commentContent.focus();
                event.preventDefault();
            }
        });
    }
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>