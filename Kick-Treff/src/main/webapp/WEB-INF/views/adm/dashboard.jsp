<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%--
  ════════════════════════════════════════════════════════════════
   ADM-MAIN-DASHBOARD · adm/dashboard.jsp
   URL: /adm/dashboard.do

   2단계 고도화:
   - 관리자 메인 히어로 영역 정리
   - 처리 대기 3종 카드: 신고 / 문의 / 48시간 초과 미기록 경기
   - 운영 통계 카드 그리드
   - 빠른 액션 링크
   - 신규 회원 / 최근 매치 / 최근 공지사항 패널
  ════════════════════════════════════════════════════════════════
--%>

<c:set var="pageTitle"  value="관리자 대시보드" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-dashboard" />
<c:set var="pageCss"    value="adm-dashboard.css" />

<c:set var="safePendingReportCount"  value="${empty pendingReportCount ? 0 : pendingReportCount}" />
<c:set var="safePendingInquiryCount" value="${empty pendingInquiryCount ? 0 : pendingInquiryCount}" />
<c:set var="safeOverdueRecordCount"  value="${empty overdueRecordCount ? 0 : overdueRecordCount}" />
<c:set var="safeTotalPending"        value="${safePendingReportCount + safePendingInquiryCount + safeOverdueRecordCount}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="adm-dashboard-page">

  <%-- ══════════════════ 1. HERO ══════════════════ --%>
  <section class="adm-hero">
    <div class="adm-hero__main">
      <div class="adm-eyebrow">ADM-MAIN · OPERATIONS CONTROL</div>

      <h1 class="adm-hero__title">
        KICK-TREFF<br>
        관리자 운영 대시보드
      </h1>

      <p class="adm-hero__desc">
        회원, 클럽, 매치, 구장, 문의, 신고 현황을 한 화면에서 확인하고
        운영 리스크를 빠르게 처리합니다.
      </p>

      <div class="adm-hero__meta">
        <span class="adm-meta-chip">
          <span class="adm-meta-chip__label">관리자</span>
          <strong><c:out value="${adminName}"/></strong>
        </span>
        <span class="adm-meta-chip">
          <span class="adm-meta-chip__label">운영 시작</span>
          <strong><c:out value="${operatingSinceDate}"/></strong>
        </span>
        <span class="adm-meta-chip">
          <span class="adm-meta-chip__label">운영일</span>
          <strong><c:out value="${operatingDays}"/>일째</strong>
        </span>
      </div>
    </div>

    <div class="adm-hero__side">
      <div class="adm-alert-card">
        <div class="adm-alert-card__label">처리 대기 합계</div>
        <div class="adm-alert-card__value">
          <c:out value="${safeTotalPending}"/>
        </div>
        <div class="adm-alert-card__unit">건</div>
        <a class="adm-alert-card__link" href="#pending">대기 항목 확인 →</a>
      </div>
    </div>
  </section>


  <%-- ══════════════════ 2. 처리 대기 3종 ══════════════════ --%>
  <section id="pending" class="adm-section">
    <div class="adm-section-head">
      <div>
        <div class="adm-section-kicker">PENDING QUEUE</div>
        <h2 class="adm-section-title">처리 대기</h2>
      </div>
      <p class="adm-section-sub">
        신고, 문의, 경기 기록 누락 항목을 우선 처리합니다.
      </p>
    </div>

    <div class="adm-pending-grid">

      <%-- 신고 관리 화면은 아직 별도 Action이 없으므로 현재는 대시보드 앵커 처리 --%>
      <a class="adm-pending-card adm-pending-card--danger"
  		 href="${ctx}/adm/report/list.do?status=1">
        <div class="adm-pending-card__icon">⚠️</div>
        <div class="adm-pending-card__body">
          <div class="adm-pending-card__label">미처리 신고</div>
          <div class="adm-pending-card__count">
            <strong><c:out value="${safePendingReportCount}"/></strong>
            <span>건</span>
          </div>
          <div class="adm-pending-card__hint">신고 목록으로 이동</div>
        </div>
      </a>

      <a class="adm-pending-card adm-pending-card--warning"
         href="${ctx}/adm/inquiryList.do">
        <div class="adm-pending-card__icon">💬</div>
        <div class="adm-pending-card__body">
          <div class="adm-pending-card__label">미답변 문의</div>
          <div class="adm-pending-card__count">
            <strong><c:out value="${safePendingInquiryCount}"/></strong>
            <span>건</span>
          </div>
          <div class="adm-pending-card__hint">문의 목록으로 이동</div>
        </div>
      </a>

      <a class="adm-pending-card adm-pending-card--info"
         href="${ctx}/com/match/list.do">
        <div class="adm-pending-card__icon">📝</div>
        <div class="adm-pending-card__body">
          <div class="adm-pending-card__label">48시간 초과 미기록 경기</div>
          <div class="adm-pending-card__count">
            <strong><c:out value="${safeOverdueRecordCount}"/></strong>
            <span>건</span>
          </div>
          <div class="adm-pending-card__hint">매치 목록에서 확인</div>
        </div>
      </a>

    </div>
  </section>


  <%-- ══════════════════ 3. 운영 통계 ══════════════════ --%>
  <section id="stats" class="adm-section">
    <div class="adm-section-head">
      <div>
        <div class="adm-section-kicker">LIVE STATS</div>
        <h2 class="adm-section-title">운영 통계</h2>
      </div>
      <p class="adm-section-sub">
        DB 기준으로 집계한 서비스 핵심 지표입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty stats}">
        <div class="bs-empty">
          <div class="bs-empty-icon">📊</div>
          <div class="bs-empty-msg">통계 데이터가 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="adm-stats-grid">
          <c:forEach var="entry" items="${stats}">
            <c:set var="stat" value="${entry.value}" />

            <c:set var="statHref" value="${ctx}/adm/dashboard.do#stats" />
            <c:choose>
              <c:when test="${entry.key eq 'totalUsers'}">
				 <c:set var="statHref" value="${ctx}/adm/user/list.do" />
			  </c:when>
              <c:when test="${entry.key eq 'totalClubs'}">
                <c:set var="statHref" value="${ctx}/com/team/list.do" />
              </c:when>
              <c:when test="${entry.key eq 'totalMatches'}">
                <c:set var="statHref" value="${ctx}/com/match/list.do" />  
              </c:when>
              <c:when test="${entry.key eq 'totalStadiums'}">
				 <c:set var="statHref" value="${ctx}/adm/stadium/list.do" />
			  </c:when> 
			  <c:when test="${entry.key eq 'totalRefs'}">
				 <c:set var="statHref" value="${ctx}/adm/referee/list.do" />
			  </c:when>
              <c:when test="${entry.key eq 'pendingInquiry'}">
                <c:set var="statHref" value="${ctx}/adm/inquiryList.do" />
              </c:when>
              <c:when test="${entry.key eq 'pendingReport'}">
                <c:set var="statHref" value="${ctx}/adm/report/list.do?status=1" />
              </c:when>
            </c:choose>

            <a class="adm-stat-card" href="${statHref}">
              <div class="adm-stat-card__label">
                <c:out value="${stat.label}"/>
              </div>
              <div class="adm-stat-card__value">
                <c:out value="${stat.value}"/>
              </div>
              <div class="adm-stat-card__meta">
                <span class="adm-stat-card__change">
                  <c:out value="${stat.change}"/>
                </span>
                <span class="adm-stat-card__period">
                  <c:out value="${stat.period}"/>
                </span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>


  <%-- ══════════════════ 4. 빠른 액션 ══════════════════ --%>
  <section id="quick" class="adm-section">
    <div class="adm-section-head">
      <div>
        <div class="adm-section-kicker">QUICK ACTIONS</div>
        <h2 class="adm-section-title">빠른 액션</h2>
      </div>
      <p class="adm-section-sub">
        시연 중 바로 이동할 관리 기능입니다.
      </p>
    </div>

    <div class="adm-quick-grid">

      <a class="adm-quick-action" href="${ctx}/adm/notice/createForm.do">
        <span class="adm-quick-action__icon">✍️</span>
        <span class="adm-quick-action__body">
          <strong>공지 작성</strong>
          <em>서비스 공지 등록</em>
        </span>
        <span class="adm-quick-action__arrow">→</span>
      </a>

      <a class="adm-quick-action" href="${ctx}/adm/notice/list.do">
        <span class="adm-quick-action__icon">📢</span>
        <span class="adm-quick-action__body">
          <strong>공지 관리</strong>
          <em>공지 목록/수정/삭제</em>
        </span>
        <span class="adm-quick-action__arrow">→</span>
      </a>

      <a class="adm-quick-action" href="${ctx}/adm/inquiryList.do">
        <span class="adm-quick-action__icon">💬</span>
        <span class="adm-quick-action__body">
          <strong>문의 관리</strong>
          <em>1:1 문의 답변</em>
        </span>
        <span class="adm-quick-action__arrow">→</span>
      </a>

      <a class="adm-quick-action" href="${ctx}/com/match/list.do">
        <span class="adm-quick-action__icon">⚽</span>
        <span class="adm-quick-action__body">
          <strong>매치 확인</strong>
          <em>전체 매치 흐름 점검</em>
        </span>
        <span class="adm-quick-action__arrow">→</span>
      </a>

      <a class="adm-quick-action" href="${ctx}/adm/user/list.do">
		  <span class="adm-quick-action__icon">👥</span>
		  <span class="adm-quick-action__body">
		    <strong>회원 관리</strong>
		    <em>회원 조회/상태 변경</em>
		  </span>
		  <span class="adm-quick-action__arrow">→</span>
		</a>

      <a class="adm-quick-action" href="${ctx}/adm/stadium/list.do">
		  <span class="adm-quick-action__icon">🏟️</span>
		  <span class="adm-quick-action__body">
		    <strong>구장 관리</strong>
		    <em>구장 조회/상태 변경</em>
		  </span>
		  <span class="adm-quick-action__arrow">→</span>
		</a>
		
	  <a class="adm-quick-action" href="${ctx}/adm/referee/createForm.do">
		  <span class="adm-quick-action__icon">🧑‍⚖️</span>
		  <span class="adm-quick-action__body">
		    <strong>심판 생성</strong>
		    <em>REF 계정 등록/배정</em>
		  </span>
		  <span class="adm-quick-action__arrow">→</span>
		</a>

    </div>
  </section>


  <%-- ══════════════════ 5. 최근 데이터 패널 ══════════════════ --%>
  <section class="adm-section">
    <div class="adm-data-grid">

      <%-- 신규 가입 회원 --%>
      <article class="adm-panel">
        <div class="adm-panel-head">
          <div>
            <div class="adm-panel-kicker">NEW USERS</div>
            <h3 class="adm-panel-title">신규 가입 회원</h3>
          </div>
          <span class="adm-panel-more adm-panel-more--disabled">회원 관리 준비중</span>
        </div>

        <div class="adm-panel-body">
          <c:choose>
            <c:when test="${empty newUsers}">
              <div class="bs-empty">
                <div class="bs-empty-icon">👤</div>
                <div class="bs-empty-msg">신규 가입 회원이 없습니다</div>
              </div>
            </c:when>
            <c:otherwise>
              <div class="adm-list">
                <c:forEach var="u" items="${newUsers}">
                  <div class="adm-list-item adm-list-item--static">
                    <div class="adm-list-icon">👤</div>
                    <div class="adm-list-body">
                      <div class="adm-list-title">
                        <c:out value="${u.nickname}"/>
                      </div>
                      <div class="adm-list-sub">
                        @<c:out value="${u.loginId}"/>
                      </div>
                    </div>
                    <div class="adm-list-meta">
                      <fmt:formatDate value="${u.createdAt}" pattern="MM.dd"/>
                    </div>
                  </div>
                </c:forEach>
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </article>


      <%-- 최근 매치 --%>
      <article class="adm-panel">
        <div class="adm-panel-head">
          <div>
            <div class="adm-panel-kicker">RECENT MATCHES</div>
            <h3 class="adm-panel-title">최근 매치</h3>
          </div>
          <a class="adm-panel-more" href="${ctx}/com/match/list.do">전체 →</a>
        </div>

        <div class="adm-panel-body">
          <c:choose>
            <c:when test="${empty recentMatches}">
              <div class="bs-empty">
                <div class="bs-empty-icon">⚽</div>
                <div class="bs-empty-msg">최근 매치가 없습니다</div>
              </div>
            </c:when>
            <c:otherwise>
              <div class="adm-list">
                <c:forEach var="m" items="${recentMatches}">
                  <c:set var="matchBadgeClass" value="badge-completed" />
                  <c:choose>
                    <c:when test="${m.status eq '모집'}">
                      <c:set var="matchBadgeClass" value="badge-recruiting" />
                    </c:when>
                    <c:when test="${m.status eq '예정'}">
                      <c:set var="matchBadgeClass" value="badge-confirmed" />
                    </c:when>
                    <c:when test="${m.status eq '완료'}">
                      <c:set var="matchBadgeClass" value="badge-completed" />
                    </c:when>
                    <c:when test="${m.status eq '취소'}">
                      <c:set var="matchBadgeClass" value="badge-canceled" />
                    </c:when>
                  </c:choose>

                  <a class="adm-list-item" href="${ctx}/com/match/detail.do?match_num=${m.matchNum}">
                    <div class="adm-list-icon">⚽</div>
                    <div class="adm-list-body">
                      <div class="adm-list-title">
                        <c:out value="${m.title}"/>
                      </div>
                      <div class="adm-list-sub">
                        📍 <c:out value="${m.venue}"/>
                      </div>
                    </div>
                    <div class="adm-list-side">
                      <span class="bs-badge ${matchBadgeClass}">
                        <span class="bs-dot"></span>
                        <c:out value="${m.status}"/>
                      </span>
                      <span class="adm-list-meta">
                        <fmt:formatDate value="${m.date}" pattern="MM.dd"/>
                      </span>
                    </div>
                  </a>
                </c:forEach>
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </article>

    </div>
  </section>


  <%-- ══════════════════ 6. 최근 공지사항 ══════════════════ --%>
  <section class="adm-section adm-section--last">
    <article class="adm-panel">
      <div class="adm-panel-head">
        <div>
          <div class="adm-panel-kicker">RECENT NOTICE</div>
          <h3 class="adm-panel-title">최근 공지사항</h3>
        </div>
        <a class="adm-panel-more" href="${ctx}/adm/notice/list.do">관리 →</a>
      </div>

      <div class="adm-panel-body">
        <c:choose>
          <c:when test="${empty notices}">
            <div class="bs-empty">
              <div class="bs-empty-icon">📢</div>
              <div class="bs-empty-msg">공지사항이 없습니다</div>
            </div>
          </c:when>
          <c:otherwise>
            <div class="adm-notice-list">
              <c:forEach var="n" items="${notices}">
                <a class="adm-notice-item" href="${ctx}/adm/noticeDetail.do?notice_num=${n.noticeNum}">
                  <span class="adm-notice-tag">NOTICE</span>
                  <span class="adm-notice-title">
                    <c:out value="${n.title}"/>
                  </span>
                  <span class="adm-notice-date">
                    <fmt:formatDate value="${n.date}" pattern="yyyy.MM.dd"/>
                  </span>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </article>
  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>