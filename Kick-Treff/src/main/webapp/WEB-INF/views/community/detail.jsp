 <%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  USR-COMU-01.03 / 01.05 / 01.06 / 01.07
  자유게시판 게시글 상세 + 댓글 화면

  권장 경로
  - JSP : /WEB-INF/views/community/detail.jsp
  - CSS : /css/pages/community-detail.css
  - URL : /com/community/detail.do?boardNum={board_num}

  Action에서 전달하면 바로 출력되는 request attributes
  - post 또는 board       : kr.community.vo.CommunityVO
  - commentList          : 댓글 목록. 권장 필드명 comment_num, user_num, nickname, content, created_at, updated_at
  - commentCount         : 댓글 수. 없으면 fn:length(commentList) 사용
  - prevPost, nextPost   : 이전/다음 글. 선택
  - listUrl, updateUrl, deleteUrl, commentWriteUrl, commentDeleteUrl, reportPostUrl, reportCommentUrl : 선택

  form parameter
  - 게시글 삭제 : boardNum, board_num
  - 댓글 작성   : boardNum, board_num, content
  - 댓글 삭제   : boardNum, board_num, commentNum, comment_num

  보안
  - 본문/제목/댓글 출력은 c:out으로 escape 처리
  - 댓글 입력은 클라이언트 1차 검증, 서버 검증 필수
═══════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="자유게시판 상세" />
<c:set var="activeNav" value="community" />
<c:set var="pageCss" value="community-detail.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<%-- post라는 이름을 우선 사용하되, 기존 Action에서 board로 넘겨도 대응 --%>
<c:if test="${empty post and not empty board}">
  <c:set var="post" value="${board}" />
</c:if>

<%-- URL fallback --%>
<c:if test="${empty listUrl}">
  <c:set var="listUrl" value="${ctx}/com/community/list.do" />
</c:if>
<c:if test="${empty updateUrl}">
  <c:set var="updateUrl" value="${ctx}/com/community/updateForm.do" />
</c:if>
<c:if test="${empty deleteUrl}">
  <c:set var="deleteUrl" value="${ctx}/com/community/delete.do" />
</c:if>
<c:if test="${empty commentWriteUrl}">
  <c:set var="commentWriteUrl" value="${ctx}/com/community/comment/write.do" />
</c:if>
<c:if test="${empty commentDeleteUrl}">
  <c:set var="commentDeleteUrl" value="${ctx}/com/community/comment/delete.do" />
</c:if>
<c:if test="${empty reportPostUrl and not empty post}">
  <c:set var="reportPostUrl" value="${ctx}/cs/report/writeForm.do?targetType=POST&amp;targetId=${post.board_num}" />
</c:if>
<c:if test="${empty reportCommentUrl}">
  <c:set var="reportCommentUrl" value="${ctx}/cs/report/writeForm.do" />
</c:if>

<c:set var="currentCategory" value="${empty post ? param.category : post.category}" />
<c:set var="isWriter" value="${not empty sessionScope.user_num and not empty post and post.user_num eq sessionScope.user_num}" />
<c:set var="isLoggedIn" value="${not empty sessionScope.user_num}" />
<c:set var="isReferee" value="${not empty sessionScope.loginUser and sessionScope.loginUser.role eq 3}" />
<c:set var="commentTotal" value="${empty commentCount ? (empty commentList ? 0 : fn:length(commentList)) : commentCount}" />

<div class="cd-page">

  <%-- LEFT NAV --%>
  <aside class="cd-left" aria-label="커뮤니티 메뉴">
    <div class="cd-left-section">
      <div class="cd-left-label">BOARD</div>
      <a class="cd-left-item ${empty currentCategory or currentCategory eq 'all' or currentCategory eq 0 ? 'on' : ''}"
         href="${ctx}/com/community/list.do?category=all">
        <span class="cd-left-icon">📋</span>
        <span class="cd-left-text">자유게시판</span>
      </a>
      <a class="cd-left-item ${currentCategory eq 1 or currentCategory eq 4 ? 'on' : ''}"
         href="${ctx}/com/community/list.do?category=1">
        <span class="cd-left-icon">🙋</span>
        <span class="cd-left-text">팀원 모집</span>
      </a>
      <a class="cd-left-item ${currentCategory eq 2 ? 'on' : ''}"
         href="${ctx}/com/community/list.do?category=2">
        <span class="cd-left-icon">💡</span>
        <span class="cd-left-text">정보</span>
      </a>
      <a class="cd-left-item ${currentCategory eq 3 ? 'on' : ''}"
         href="${ctx}/com/community/list.do?category=3">
        <span class="cd-left-icon">🏆</span>
        <span class="cd-left-text">경기 후기</span>
      </a>
    </div>

    <div class="cd-left-divider"></div>

    <div class="cd-left-section">
      <div class="cd-left-label">SUPPORT</div>
      <a class="cd-left-item" href="${ctx}/com/notice/list.do">
        <span class="cd-left-icon">📢</span>
        <span class="cd-left-text">공지사항</span>
      </a>
      <a class="cd-left-item" href="${ctx}/cs/faq.do">
        <span class="cd-left-icon">?</span>
        <span class="cd-left-text">FAQ</span>
      </a>
      <a class="cd-left-item" href="${ctx}/cs/inquiryWriteForm.do">
        <span class="cd-left-icon">💬</span>
        <span class="cd-left-text">1:1 문의</span>
      </a>
    </div>

    <div class="cd-left-card">
      <div class="cd-left-card-title">COMMUNITY</div>
      <p>게시글 상세에서는 본문, 첨부 이미지, 댓글, 신고 진입점을 한 번에 확인합니다.</p>
    </div>
  </aside>

  <%-- MAIN --%>
  <section class="cd-main">
    <nav class="cd-breadcrumb" aria-label="현재 위치">
      <a href="${ctx}/main/main.do">HOME</a>
      <span>/</span>
      <a href="${listUrl}">COMMUNITY</a>
      <span>/</span>
      <strong>DETAIL</strong>
    </nav>

    <div class="cd-topbar">
      <div>
        <div class="cd-kicker">USR · COMU · DETAIL</div>
        <h1 class="cd-page-title">FREE BOARD <span>DETAIL</span></h1>
        <p class="cd-desc">자유게시판 게시글 상세 내용과 댓글을 확인합니다.</p>
      </div>
      <div class="cd-top-actions">
        <a class="cd-btn cd-btn-ghost" href="${listUrl}">목록</a>
        <c:if test="${isLoggedIn and not isWriter and not isReferee and not empty post}">
          <a class="cd-btn cd-btn-report" href="${reportPostUrl}">신고</a>
        </c:if>
      </div>
    </div>

    <c:choose>
      <c:when test="${empty community}">
        <section class="cd-empty-card">
          <div class="cd-empty-icon">⚽</div>
          <h2 class="cd-empty-title">게시글을 찾을 수 없습니다</h2>
          <p class="cd-empty-desc">삭제되었거나 존재하지 않는 게시글입니다.</p>
          <a class="cd-btn cd-btn-primary" href="${listUrl}">목록으로 이동</a>
        </section>
      </c:when>

      <c:otherwise>
        <article class="cd-article">
          <header class="cd-article-head">
            <div class="cd-badge-row">
              <c:choose>
                <c:when test="${community.category eq 1 or communityt.category eq 4}">
                  <span class="cd-cat cd-cat-recruit">팀원 모집</span>
                </c:when>
                <c:when test="${community.category eq 2}">
                  <span class="cd-cat cd-cat-info">정보</span>
                </c:when>
                <c:when test="${community.category eq 3}">
                  <span class="cd-cat cd-cat-review">경기 후기</span>
                </c:when>
                <c:otherwise>
                  <span class="cd-cat cd-cat-free">자유</span>
                </c:otherwise>
              </c:choose>

              <span class="cd-badge">BOARD #<c:out value="${community.board_num}" /></span>
              <c:if test="${not empty community.updated_at}">
                <span class="cd-badge cd-badge-lime">수정됨</span>
              </c:if>
            </div>

            <div class="cd-title-row">
              <h2 class="cd-title"><c:out value="${community.title}" /></h2>
              <c:if test="${isWriter}">
                <div class="cd-post-actions">
                  <a class="cd-btn cd-btn-outline cd-btn-sm" href="${updateUrl}?boardNum=${community.board_num}">수정</a>
                  <form class="cd-inline-form"
                        action="${deleteUrl}"
                        method="post"
                        onsubmit="return confirm('정말 이 게시글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                    <input type="hidden" name="boardNum" value="${community.board_num}">
                    <input type="hidden" name="board_num" value="${community.board_num}">
                    <button class="cd-btn cd-btn-danger cd-btn-sm" type="submit">삭제</button>
                  </form>
                </div>
              </c:if>
            </div>

            <div class="cd-author-row">
              <div class="cd-author">
                <div class="cd-avatar">
                  <c:choose>
                    <c:when test="${not empty community.nickname}">
                      <c:out value="${fn:substring(community.nickname, 0, 1)}" />
                    </c:when>
                    <c:otherwise>U</c:otherwise>
                  </c:choose>
                </div>
                <div>
                  <div class="cd-author-name"><c:out value="${community.nickname}" default="알 수 없음" /></div>
                  <div class="cd-author-sub">USER #<c:out value="${community.user_num}" /></div>
                </div>
              </div>

              <div class="cd-meta-list">
                <span class="cd-meta-item">작성일 <strong><fmt:formatDate value="${community.created_at}" pattern="yyyy.MM.dd" /></strong></span>
                <c:if test="${not empty post.updated_at}">
                  <span class="cd-meta-item">수정일 <strong><fmt:formatDate value="${community.updated_at}" pattern="yyyy.MM.dd" /></strong></span>
                </c:if>
                <span class="cd-meta-item">조회 <strong><c:out value="${community.view_count}" /></strong></span>
                <span class="cd-meta-item">댓글 <strong><c:out value="${commentTotal}" /></strong></span>
              </div>
            </div>
          </header>

          <section class="cd-content-box">
            <div class="cd-content-label">CONTENT</div>
            <div class="cd-content"><c:out value="${community.content}" /></div>

            <c:if test="${not empty community.image1 or not empty community.image2 or not empty community.image3}">
              <div class="cd-image-grid" aria-label="첨부 이미지">
                <c:if test="${not empty community.image1}">
                  <a class="cd-image-link" href="${ctx}/upload/community/${fn:escapeXml(community.image1)}" target="_blank" rel="noopener">
                    <img src="${ctx}/upload/community/${fn:escapeXml(community.image1)}" alt="첨부 이미지 1">
                    <span><c:out value="${community.image1}" /></span>
                  </a>
                </c:if>
                <c:if test="${not empty community.image2}">
                  <a class="cd-image-link" href="${ctx}/upload/community/${fn:escapeXml(community.image2)}" target="_blank" rel="noopener">
                    <img src="${ctx}/upload/community/${fn:escapeXml(community.image2)}" alt="첨부 이미지 2">
                    <span><c:out value="${community.image2}" /></span>
                  </a>
                </c:if>
                <c:if test="${not empty community.image3}">
                  <a class="cd-image-link" href="${ctx}/upload/community/${fn:escapeXml(community.image3)}" target="_blank" rel="noopener">
                    <img src="${ctx}/upload/community/${fn:escapeXml(community.image3)}" alt="첨부 이미지 3">
                    <span><c:out value="${community.image3}" /></span>
                  </a>
                </c:if>
              </div>
            </c:if>
          </section>

          <footer class="cd-article-actions">
            <a class="cd-btn cd-btn-ghost" href="${listUrl}">← 목록으로</a>
            <div class="cd-action-right">
              <c:if test="${isLoggedIn and not isWriter and not isReferee}">
                <a class="cd-btn cd-btn-report" href="${reportPostUrl}">부적절한 글 신고</a>
              </c:if>
              <c:if test="${isWriter}">
                <a class="cd-btn cd-btn-outline" href="${updateUrl}?boardNum=${community.board_num}">수정하기</a>
                <form class="cd-inline-form"
                      action="${deleteUrl}"
                      method="post"
                      onsubmit="return confirm('정말 이 게시글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                  <input type="hidden" name="boardNum" value="${community.board_num}">
                  <input type="hidden" name="board_num" value="${community.board_num}">
                  <button class="cd-btn cd-btn-danger" type="submit">삭제하기</button>
                </form>
              </c:if>
            </div>
          </footer>
        </article>

        <div class="cd-move-box">
          <c:choose>
            <c:when test="${not empty prevPost}">
              <a class="cd-move-item" href="${ctx}/com/community/detail.do?boardNum=${prevPost.board_num}">
                <span class="cd-move-label">PREV</span>
                <strong><c:out value="${prevPost.title}" /></strong>
              </a>
            </c:when>
            <c:otherwise>
              <div class="cd-move-item disabled">
                <span class="cd-move-label">PREV</span>
                <strong>이전 글이 없습니다</strong>
              </div>
            </c:otherwise>
          </c:choose>

          <c:choose>
            <c:when test="${not empty nextPost}">
              <a class="cd-move-item" href="${ctx}/com/community/detail.do?boardNum=${nextPost.board_num}">
                <span class="cd-move-label">NEXT</span>
                <strong><c:out value="${nextPost.title}" /></strong>
              </a>
            </c:when>
            <c:otherwise>
              <div class="cd-move-item disabled">
                <span class="cd-move-label">NEXT</span>
                <strong>다음 글이 없습니다</strong>
              </div>
            </c:otherwise>
          </c:choose>
        </div>

        <%-- COMMENTS --%>
        <section class="cd-comment-card">
          <div class="cd-section-title-row">
            <h3 class="cd-section-title">댓글</h3>
            <span class="cd-comment-count"><c:out value="${commentTotal}" /> comments</span>
          </div>

          <c:choose>
            <c:when test="${not isLoggedIn}">
              <div class="cd-login-guide">
                <div>
                  <strong>로그인 후 댓글을 작성할 수 있습니다.</strong>
                  <p>게시글 조회는 비로그인 상태에서도 가능하지만 댓글 작성은 로그인 사용자만 가능합니다.</p>
                </div>
                <a class="cd-btn cd-btn-primary cd-btn-sm" href="${ctx}/users/loginUserForm.do">로그인</a>
              </div>
            </c:when>
            <c:when test="${isReferee}">
              <div class="cd-login-guide muted">
                <div>
                  <strong>심판 계정은 댓글 작성이 제한됩니다.</strong>
                  <p>심판 계정은 경기 기록용 계정이므로 커뮤니티 작성 기능을 사용할 수 없습니다.</p>
                </div>
              </div>
            </c:when>
            <c:otherwise>
              <form id="commentForm" class="cd-comment-form" action="${commentWriteUrl}" method="post">
                <input type="hidden" name="boardNum" value="${post.board_num}">
                <input type="hidden" name="board_num" value="${post.board_num}">
                <textarea id="commentContent"
                          class="cd-textarea"
                          name="content"
                          maxlength="500"
                          placeholder="댓글을 입력하세요. 최대 500자"></textarea>
                <div class="cd-comment-form-bottom">
                  <div class="cd-hint">대댓글은 지원하지 않습니다. <span id="commentCounter" class="cd-counter">0 / 500</span></div>
                  <button type="submit" class="cd-btn cd-btn-primary">댓글 등록</button>
                </div>
              </form>
            </c:otherwise>
          </c:choose>

          <c:choose>
            <c:when test="${not empty commentList}">
              <div class="cd-comment-list">
                <c:forEach var="comment" items="${commentList}">
                  <article class="cd-comment">
                    <div class="cd-avatar cd-avatar-sm">
                      <c:choose>
                        <c:when test="${not empty comment.nickname}">
                          <c:out value="${fn:substring(comment.nickname, 0, 1)}" />
                        </c:when>
                        <c:otherwise>U</c:otherwise>
                      </c:choose>
                    </div>

                    <div class="cd-comment-main">
                      <div class="cd-comment-head">
                        <div>
                          <div class="cd-comment-name"><c:out value="${comment.nickname}" default="알 수 없음" /></div>
                          <div class="cd-comment-date">
                            <fmt:formatDate value="${comment.created_at}" pattern="yyyy.MM.dd HH:mm" />
                            <c:if test="${not empty comment.updated_at}"> · 수정됨</c:if>
                          </div>
                        </div>

                        <div class="cd-comment-actions">
                          <c:if test="${isLoggedIn and not isReferee and comment.user_num ne sessionScope.user_num}">
                            <a class="cd-btn cd-btn-report cd-btn-sm"
                               href="${reportCommentUrl}?targetType=COMMENT&amp;targetId=${comment.comment_num}">신고</a>
                          </c:if>
                          <c:if test="${comment.user_num eq sessionScope.user_num}">
                            <form class="cd-inline-form"
                                  action="${commentDeleteUrl}"
                                  method="post"
                                  onsubmit="return confirm('댓글을 삭제하시겠습니까? 삭제 후 복구할 수 없습니다.');">
                              <input type="hidden" name="boardNum" value="${post.board_num}">
                              <input type="hidden" name="board_num" value="${post.board_num}">
                              <input type="hidden" name="commentNum" value="${comment.comment_num}">
                              <input type="hidden" name="comment_num" value="${comment.comment_num}">
                              <button class="cd-btn cd-btn-danger cd-btn-sm" type="submit">삭제</button>
                            </form>
                          </c:if>
                        </div>
                      </div>

                      <div class="cd-comment-content"><c:out value="${comment.content}" /></div>
                    </div>
                  </article>
                </c:forEach>
              </div>
            </c:when>
            <c:otherwise>
              <div class="cd-empty-comment">
                <div class="cd-empty-icon">💬</div>
                <div class="cd-empty-title">아직 댓글이 없습니다</div>
                <div class="cd-empty-desc">첫 댓글을 남겨 커뮤니티와 이야기를 시작해보세요.</div>
              </div>
            </c:otherwise>
          </c:choose>
        </section>
      </c:otherwise>
    </c:choose>
  </section>

  <%-- RIGHT PANEL --%>
  <aside class="cd-right" aria-label="커뮤니티 부가 정보">
    <a class="cd-write-large" href="${ctx}/com/community/writeForm.do">✏ 글쓰기</a>

    <section class="cd-side-block">
      <h2 class="cd-side-title">POST GUIDE</h2>
      <div class="cd-guide-card">
        <div class="cd-guide-icon">🛡️</div>
        <div class="cd-guide-title">건강한 커뮤니티를 유지해주세요</div>
        <p>비방, 욕설, 개인정보 노출, 광고성 게시글은 신고 접수 후 삭제될 수 있습니다.</p>
      </div>
    </section>

    <section class="cd-side-block">
      <h2 class="cd-side-title">QUICK LINKS</h2>
      <div class="cd-quick-list">
        <a class="cd-quick-item" href="${ctx}/com/community/list.do">자유게시판 목록 <span>→</span></a>
        <a class="cd-quick-item" href="${ctx}/com/match/list.do">매치 찾기 <span>→</span></a>
        <a class="cd-quick-item" href="${ctx}/com/team/list.do">클럽 찾기 <span>→</span></a>
        <a class="cd-quick-item" href="${ctx}/cs/inquiryWriteForm.do">1:1 문의 <span>→</span></a>
      </div>
    </section>

    <section class="cd-side-block accent">
      <div class="cd-accent-label">KICK-TREFF</div>
      <p>좋은 글은 팀과 매치를 연결합니다. 경험을 공유하고 함께 뛸 사람을 찾아보세요.</p>
    </section>
  </aside>
</div>

<script>
document.addEventListener('DOMContentLoaded', function () {
  const commentForm = document.getElementById('commentForm');
  const commentContent = document.getElementById('commentContent');
  const commentCounter = document.getElementById('commentCounter');
  const MAX_COMMENT = 500;

  function updateCommentCounter() {
    if (!commentContent || !commentCounter) return;

    const length = commentContent.value.length;
    commentCounter.textContent = length + ' / ' + MAX_COMMENT;
    commentCounter.classList.toggle('over', length > MAX_COMMENT);
  }

  if (commentContent) {
    updateCommentCounter();
    commentContent.addEventListener('input', updateCommentCounter);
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
