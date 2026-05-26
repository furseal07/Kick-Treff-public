<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle" value="내 가입 신청" />
<%-- <c:set var="activeNav" value="team" /> --%>
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-my-apps" />
<c:set var="pageCss" value="team-join-applications.css?v=2" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="join-app-page">

  <section class="join-app-hero">
    <div class="join-app-hero-text">
      <div class="join-app-kicker">CLUB JOIN REQUESTS</div>
      <h1>내 가입 신청</h1>
      <p>
        내가 보낸 클럽 가입 신청의 처리 상태를 확인하고,
  		신청중인 요청은 직접 취소할 수 있습니다.
      </p>
    </div>

    <div class="join-app-summary">
      <div class="summary-card primary">
        <span class="summary-label">전체 신청</span>
        <strong>${allCount}</strong>
      </div>
      <div class="summary-card">
        <span class="summary-label">신청중</span>
        <strong>${pendingCount}</strong>
      </div>
      <div class="summary-card">
        <span class="summary-label">승인됨</span>
        <strong>${approvedCount}</strong>
      </div>
    </div>
  </section>

  <c:if test="${not empty param.result}">
    <c:choose>
      <c:when test="${param.result eq 'cancelSuccess'}">
        <div class="join-app-alert success">
          <span>✓</span>
          <p>가입 신청이 취소되었습니다.</p>
        </div>
      </c:when>

      <c:when test="${param.result eq 'cancelNotAllowed'}">
        <div class="join-app-alert warning">
          <span>!</span>
          <p>이미 처리된 신청은 취소할 수 없습니다.</p>
        </div>
      </c:when>

      <c:when test="${param.result eq 'invalidRequest'}">
        <div class="join-app-alert danger">
          <span>!</span>
          <p>잘못된 요청입니다.</p>
        </div>
      </c:when>

      <c:when test="${param.result eq 'methodNotAllowed'}">
        <div class="join-app-alert danger">
          <span>!</span>
          <p>올바르지 않은 요청 방식입니다.</p>
        </div>
      </c:when>

      <c:when test="${param.result eq 'cancelFailed'}">
        <div class="join-app-alert danger">
          <span>!</span>
          <p>신청 취소 중 오류가 발생했습니다.</p>
        </div>
      </c:when>
    </c:choose>
  </c:if>

  <section class="join-app-toolbar">

    <div class="status-tabs" aria-label="가입 신청 상태 필터">
      <c:url var="allUrl" value="/user/team/applications.do">
        <c:if test="${not empty keyword}">
          <c:param name="keyword" value="${keyword}" />
        </c:if>
      </c:url>
      <a class="status-tab ${selectedStatus == 0 ? 'on' : ''}" href="${allUrl}">
        전체 <span>${allCount}</span>
      </a>

      <c:url var="pendingUrl" value="/user/team/applications.do">
        <c:param name="status" value="1" />
        <c:if test="${not empty keyword}">
          <c:param name="keyword" value="${keyword}" />
        </c:if>
      </c:url>
      <a class="status-tab pending ${selectedStatus == 1 ? 'on' : ''}" href="${pendingUrl}">
        신청중 <span>${pendingCount}</span>
      </a>

      <c:url var="approvedUrl" value="/user/team/applications.do">
        <c:param name="status" value="2" />
        <c:if test="${not empty keyword}">
          <c:param name="keyword" value="${keyword}" />
        </c:if>
      </c:url>
      <a class="status-tab approved ${selectedStatus == 2 ? 'on' : ''}" href="${approvedUrl}">
        승인됨 <span>${approvedCount}</span>
      </a>

      <c:url var="rejectedUrl" value="/user/team/applications.do">
        <c:param name="status" value="3" />
        <c:if test="${not empty keyword}">
          <c:param name="keyword" value="${keyword}" />
        </c:if>
      </c:url>
      <a class="status-tab rejected ${selectedStatus == 3 ? 'on' : ''}" href="${rejectedUrl}">
        거절됨 <span>${rejectedCount}</span>
      </a>

      <c:url var="canceledUrl" value="/user/team/applications.do">
        <c:param name="status" value="4" />
        <c:if test="${not empty keyword}">
          <c:param name="keyword" value="${keyword}" />
        </c:if>
      </c:url>
      <a class="status-tab canceled ${selectedStatus == 4 ? 'on' : ''}" href="${canceledUrl}">
        취소됨 <span>${canceledCount}</span>
      </a>
    </div>

    <div class="join-app-toolbar-right">
      <form class="join-app-search" method="get" action="${ctx}/user/team/applications.do">
        <c:if test="${selectedStatus > 0}">
          <input type="hidden" name="status" value="${selectedStatus}">
        </c:if>

        <input type="text"
               name="keyword"
               value="${fn:escapeXml(keyword)}"
               maxlength="50"
               placeholder="클럽명 검색">

        <button type="submit" class="bs-btn bs-btn-ghost bs-btn-sm">검색</button>

        <c:if test="${not empty keyword}">
          <c:url var="resetUrl" value="/user/team/applications.do">
            <c:if test="${selectedStatus > 0}">
              <c:param name="status" value="${selectedStatus}" />
            </c:if>
          </c:url>
          <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${resetUrl}">초기화</a>
        </c:if>
      </form>

      <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/user/team/list.do">
        클럽 찾기
      </a>
    </div>

  </section>

  <div class="join-app-result-line">
    <span>총 <strong>${totalCount}</strong>건</span>

    <c:if test="${not empty keyword}">
      <span class="result-chip">
        검색어:
        <c:out value="${keyword}" />
      </span>
    </c:if>
  </div>

  <c:choose>
    <c:when test="${empty joinRequestList}">
      <section class="join-app-empty">
        <div class="empty-ball">⚽</div>
        <h2>가입 신청 내역이 없습니다</h2>
        <p>
          관심 있는 클럽을 찾아 가입 신청을 보내보세요.
          신청 후 이 화면에서 진행 상태를 확인할 수 있습니다.
        </p>
        <a class="bs-btn bs-btn-primary bs-btn-md" href="${ctx}/user/team/list.do">
          클럽 찾으러 가기
        </a>
      </section>
    </c:when>

    <c:otherwise>
      <section class="join-app-list">

        <c:forEach var="app" items="${joinRequestList}">
          <article class="join-app-card status-${app.statusClass}">

            <div class="club-logo-wrap">
			  <c:choose>
			    <c:when test="${not empty app.clubPhoto}">
			
			      <c:choose>
			        <%-- 외부 URL --%>
			        <c:when test="${fn:startsWith(app.clubPhoto, 'http://') or fn:startsWith(app.clubPhoto, 'https://')}">
			          <c:set var="appClubPhotoSrc" value="${app.clubPhoto}" />
			        </c:when>
			
			        <%-- /upload/a.png, /uploads/club/a.png --%>
			        <c:when test="${fn:startsWith(app.clubPhoto, '/')}">
			          <c:set var="appClubPhotoSrc" value="${ctx}${app.clubPhoto}" />
			        </c:when>
			
			        <%-- upload/a.png, uploads/club/a.png --%>
			        <c:when test="${fn:startsWith(app.clubPhoto, 'upload/') or fn:startsWith(app.clubPhoto, 'uploads/')}">
			          <c:set var="appClubPhotoSrc" value="${ctx}/${app.clubPhoto}" />
			        </c:when>
			
			        <%-- 파일명만 있는 경우 --%>
			        <c:otherwise>
			          <c:set var="appClubPhotoSrc" value="${ctx}/upload/${app.clubPhoto}" />
			        </c:otherwise>
			      </c:choose>
			
			      <img class="club-logo"
			           src="${appClubPhotoSrc}"
			           alt="${fn:escapeXml(app.clubName)} 로고"
			           onerror="this.remove();this.parentElement.textContent='⚽';">
			
			    </c:when>
			
			    <c:otherwise>
			      <div class="club-logo fallback">
			        <c:out value="${fn:substring(app.clubName, 0, 1)}" />
			      </div>
			    </c:otherwise>
			  </c:choose>
			</div>

            <div class="join-app-main">

              <div class="join-app-card-top">
                <div class="join-app-club-info">
                  <div class="club-name-row">
                    <a class="club-name"
                       href="${ctx}/user/team/detail.do?club_num=${app.clubNum}">
                      <c:out value="${app.clubName}" />
                    </a>

                    <span class="bs-badge join-status ${app.statusClass}">
                      <span class="bs-dot"></span>
                      <c:out value="${app.statusLabel}" />
                    </span>
                  </div>

                  <div class="club-meta">
                    <span>
                      <c:choose>
                        <c:when test="${not empty app.clubRegion}">
                          <c:out value="${app.clubRegion}" />
                        </c:when>
                        <c:otherwise>지역 미설정</c:otherwise>
                      </c:choose>
                    </span>

                    <span>팀원 ${app.memberCount}명</span>

                    <c:if test="${not empty app.leaderNickname}">
                      <span>팀장 <c:out value="${app.leaderNickname}" /></span>
                    </c:if>

                    <span class="tier-mini tier-${app.clubTierClass}">
                      <c:out value="${app.clubTierLabel}" />
                    </span>

                    <span class="club-recruit ${app.clubStatusClass}">
                      <c:out value="${app.clubStatusLabel}" />
                    </span>
                  </div>
                </div>

                <div class="join-app-actions">
                  <a class="bs-btn bs-btn-ghost bs-btn-sm"
                     href="${ctx}/user/team/detail.do?club_num=${app.clubNum}">
                    상세보기
                  </a>

                  <c:if test="${app.cancelable}">
                    <form method="post"
                          action="${ctx}/user/team/applications/cancel.do"
                          onsubmit="return confirm('이 가입 신청을 취소하시겠습니까? 취소 후에는 다시 신청해야 합니다.');">

                      <input type="hidden" name="requestId" value="${app.requestId}">

                      <c:if test="${selectedStatus > 0}">
                        <input type="hidden" name="status" value="${selectedStatus}">
                      </c:if>

                      <c:if test="${not empty keyword}">
                        <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">
                      </c:if>

                      <input type="hidden" name="page" value="${currentPage}">

                      <button type="submit" class="bs-btn bs-btn-outline-red bs-btn-sm">
                        신청 취소
                      </button>
                    </form>
                  </c:if>
                </div>
              </div>

              <div class="join-app-message-box">
                <div class="message-title">신청 메시지</div>

                <c:choose>
                  <c:when test="${not empty app.requestMessage}">
                    <p><c:out value="${app.requestMessage}" /></p>
                  </c:when>

                  <c:otherwise>
                    <p class="muted">작성한 신청 메시지가 없습니다.</p>
                  </c:otherwise>
                </c:choose>
              </div>

              <c:if test="${app.status == 3 and not empty app.rejectReason}">
                <div class="reject-box">
                  <div class="message-title">거절 사유</div>
                  <p><c:out value="${app.rejectReason}" /></p>
                </div>
              </c:if>

              <div class="join-app-timeline">
                <div class="timeline-item done">
                  <span class="timeline-dot"></span>
                  <div>
                    <strong>신청 접수</strong>
                    <em>
                      <fmt:formatDate value="${app.requestedAt}" pattern="yyyy.MM.dd HH:mm" />
                    </em>
                  </div>
                </div>

                <div class="timeline-line"></div>

                <div class="timeline-item ${app.status == 1 ? 'waiting' : 'done'}">
                  <span class="timeline-dot"></span>
                  <div>
                    <strong>
                      <c:choose>
                        <c:when test="${app.status == 1}">
                          팀장 처리 대기
                        </c:when>
                        <c:otherwise>
                          <c:out value="${app.statusLabel}" />
                        </c:otherwise>
                      </c:choose>
                    </strong>

                    <em>
                      <c:choose>
                        <c:when test="${not empty app.processedAt}">
                          <fmt:formatDate value="${app.processedAt}" pattern="yyyy.MM.dd HH:mm" />
                        </c:when>
                        <c:otherwise>
                          처리 전
                        </c:otherwise>
                      </c:choose>
                    </em>
                  </div>
                </div>
              </div>

            </div>
          </article>
        </c:forEach>

      </section>

      <c:if test="${totalPages > 1}">
        <nav class="join-app-pagination" aria-label="페이지 이동">

          <c:if test="${currentPage > 1}">
            <c:url var="prevUrl" value="/user/team/applications.do">
              <c:if test="${selectedStatus > 0}">
                <c:param name="status" value="${selectedStatus}" />
              </c:if>
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${currentPage - 1}" />
            </c:url>

            <a class="page-btn" href="${prevUrl}">‹</a>
          </c:if>

          <c:forEach var="p" begin="${startPage}" end="${endPage}">
            <c:url var="pageUrl" value="/user/team/applications.do">
              <c:if test="${selectedStatus > 0}">
                <c:param name="status" value="${selectedStatus}" />
              </c:if>
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${p}" />
            </c:url>

            <a class="page-btn ${p == currentPage ? 'on' : ''}" href="${pageUrl}">
              ${p}
            </a>
          </c:forEach>

          <c:if test="${currentPage < totalPages}">
            <c:url var="nextUrl" value="/user/team/applications.do">
              <c:if test="${selectedStatus > 0}">
                <c:param name="status" value="${selectedStatus}" />
              </c:if>
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${currentPage + 1}" />
            </c:url>

            <a class="page-btn" href="${nextUrl}">›</a>
          </c:if>

        </nav>
      </c:if>
    </c:otherwise>
  </c:choose>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>