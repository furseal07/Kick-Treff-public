<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 구장 상세" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-stadiums" />
<c:set var="pageCss"    value="admin-stadium.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:choose>
  <c:when test="${empty stadium}">
    <section class="as-hero as-hero--detail">
      <div>
        <div class="as-eyebrow">ADM · STADIUM DETAIL</div>
        <h1 class="as-title">STADIUM NOT FOUND</h1>
        <p class="as-desc">구장 상세 데이터를 찾을 수 없습니다.</p>
      </div>
      <div class="as-hero-actions">
        <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/stadium/list.do">구장 목록</a>
      </div>
    </section>
  </c:when>

  <c:otherwise>
    <section class="as-hero as-hero--detail">
      <div>
        <div class="as-eyebrow">ADM · STADIUM DETAIL</div>
        <h1 class="as-title">STADIUM #<c:out value="${stadium.stadiumNum}" /></h1>
        <p class="as-desc">
          구장 운영 상태, 배정 심판, 예약/매치 현황을 확인하고 운영 상태를 변경합니다.
        </p>
      </div>

      <div class="as-hero-actions">
		 <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/stadium/list.do">구장 목록</a>
		 <a class="bs-btn bs-btn-outline-lime bs-btn-sm"
		     href="${ctx}/adm/stadium/updateForm.do?stadium_num=${stadium.stadiumNum}">
		    정보 수정
		 </a>
		 <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/com/match/list.do">매치 목록</a>
	  </div>
    </section>

    <section class="as-profile-head">
      <div class="as-photo-box">
		  <c:choose>
		    <c:when test="${not empty stadium.displayPhoto}">
		
		      <c:choose>
		        <%-- 외부 URL --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, 'http://') or fn:startsWith(stadium.displayPhoto, 'https://')}">
		          <c:set var="stadiumDetailPhotoSrc" value="${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- /upload/a.png, /uploads/stadium/a.png, /images/default-stadium.jpg --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, '/')}">
		          <c:set var="stadiumDetailPhotoSrc" value="${ctx}${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- upload/a.png, uploads/stadium/a.png, images/default-stadium.jpg --%>
		        <c:when test="${fn:startsWith(stadium.displayPhoto, 'upload/') 
		                    or fn:startsWith(stadium.displayPhoto, 'uploads/')
		                    or fn:startsWith(stadium.displayPhoto, 'images/')}">
		          <c:set var="stadiumDetailPhotoSrc" value="${ctx}/${stadium.displayPhoto}" />
		        </c:when>
		
		        <%-- 파일명만 있는 경우 --%>
		        <c:otherwise>
		          <c:set var="stadiumDetailPhotoSrc" value="${ctx}/upload/${stadium.displayPhoto}" />
		        </c:otherwise>
		      </c:choose>
		
		      <img src="${stadiumDetailPhotoSrc}" alt="구장 이미지"
		           onerror="this.style.display='none'; this.parentNode.classList.add('no-img');">
		
		    </c:when>
		
		    <c:otherwise>
		      <span>🏟️</span>
		    </c:otherwise>
		  </c:choose>
		</div>

      <div class="as-profile-main">
        <div class="as-profile-name">
          <c:out value="${stadium.displayName}" />
        </div>
        <div class="as-profile-address">
          <c:out value="${stadium.displayAddress}" />
        </div>
        <div class="as-profile-badges">
          <span class="as-status ${stadium.statusBadgeClass}">
            <span class="as-dot"></span>
            <c:out value="${stadium.statusLabel}" />
          </span>
          <span class="as-sport ${stadium.sportTypeBadgeClass}">
            <c:out value="${stadium.sportTypeLabel}" />
          </span>
          <span class="as-info-chip">
            <fmt:formatNumber value="${stadium.fee}" />원
          </span>
        </div>
      </div>

      <div class="as-profile-side">
        <div class="as-profile-side-item">
          <span>운영시간</span>
          <strong><c:out value="${stadium.operatingTimeLabel}" /></strong>
        </div>
        <div class="as-profile-side-item">
          <span>연락처</span>
          <strong><c:out value="${stadium.displayPhone}" /></strong>
        </div>
      </div>
    </section>

    <section class="as-detail-grid">
      <article class="as-detail-card success">
        <span class="as-detail-label">예정 예약</span>
        <strong class="as-detail-value"><fmt:formatNumber value="${stadium.upcomingReservationCount}" /></strong>
        <span class="as-detail-sub">오늘 이후</span>
      </article>

      <article class="as-detail-card warning">
        <span class="as-detail-label">모집/확정 경기</span>
        <strong class="as-detail-value"><fmt:formatNumber value="${stadium.activeFutureMatchCount}" /></strong>
        <span class="as-detail-sub">폐쇄 차단 기준</span>
      </article>

      <article class="as-detail-card">
        <span class="as-detail-label">완료 경기</span>
        <strong class="as-detail-value"><fmt:formatNumber value="${stadium.completedMatchCount}" /></strong>
        <span class="as-detail-sub">COMPLETED</span>
      </article>

      <article class="as-detail-card danger">
        <span class="as-detail-label">취소 경기</span>
        <strong class="as-detail-value"><fmt:formatNumber value="${stadium.canceledMatchCount}" /></strong>
        <span class="as-detail-sub">CANCELED</span>
      </article>
    </section>

    <section class="as-detail-layout">
      <div class="as-detail-main">

        <article class="as-panel">
          <div class="as-panel-head">
            <div>
              <div class="as-panel-kicker">STADIUM INFO</div>
              <h2 class="as-panel-title">구장 정보</h2>
            </div>
          </div>

          <div class="as-info-grid">
            <div class="as-info-row">
              <span>구장 번호</span>
              <strong>#<c:out value="${stadium.stadiumNum}" /></strong>
            </div>
            <div class="as-info-row">
              <span>구장명</span>
              <strong><c:out value="${stadium.displayName}" /></strong>
            </div>
            <div class="as-info-row">
              <span>종목</span>
              <strong><c:out value="${stadium.sportTypeLabel}" /></strong>
            </div>
            <div class="as-info-row">
              <span>상태</span>
              <strong><c:out value="${stadium.statusKoLabel}" /> / <c:out value="${stadium.statusLabel}" /></strong>
            </div>
            <div class="as-info-row">
              <span>운영시간</span>
              <strong><c:out value="${stadium.operatingTimeLabel}" /></strong>
            </div>
            <div class="as-info-row">
              <span>대관료</span>
              <strong><fmt:formatNumber value="${stadium.fee}" />원</strong>
            </div>
            <div class="as-info-row as-info-row--wide">
              <span>주소</span>
              <strong><c:out value="${stadium.displayAddress}" /></strong>
            </div>
          </div>

          <div class="as-content-box">
            <div class="as-content-label">구장 소개</div>
            <p class="as-content-text"><c:out value="${stadium.displayDescri}" /></p>
          </div>
        </article>

        <article class="as-panel">
          <div class="as-panel-head">
            <div>
              <div class="as-panel-kicker">MATCH STATUS</div>
              <h2 class="as-panel-title">구장별 경기 현황</h2>
            </div>
            <a class="as-panel-more" href="${ctx}/com/match/list.do">전체 매치 →</a>
          </div>

          <div class="as-match-status-grid">
            <div class="as-match-status-item">
              <span>RECRUITING</span>
              <strong><fmt:formatNumber value="${stadium.recruitingMatchCount}" /></strong>
            </div>
            <div class="as-match-status-item">
              <span>CONFIRMED</span>
              <strong><fmt:formatNumber value="${stadium.confirmedMatchCount}" /></strong>
            </div>
            <div class="as-match-status-item">
              <span>COMPLETED</span>
              <strong><fmt:formatNumber value="${stadium.completedMatchCount}" /></strong>
            </div>
            <div class="as-match-status-item">
              <span>CANCELED</span>
              <strong><fmt:formatNumber value="${stadium.canceledMatchCount}" /></strong>
            </div>
          </div>
        </article>

      </div>

      <aside class="as-detail-side">

        <article class="as-panel">
          <div class="as-panel-head">
            <div>
              <div class="as-panel-kicker">REFEREE</div>
              <h2 class="as-panel-title">담당 심판</h2>
            </div>
          </div>

          <div class="as-ref-card">
            <div class="as-ref-avatar">REF</div>
            <div>
              <div class="as-ref-card-name"><c:out value="${stadium.displayRefNickname}" /></div>
              <div class="as-ref-card-id">@<c:out value="${stadium.displayRefLoginId}" /></div>
              <div class="as-ref-card-meta">
                회원번호 #<c:out value="${stadium.refUserNum}" /> ·
                <c:out value="${stadium.refStatusLabel}" />
              </div>
            </div>
          </div>

          <div class="as-side-hint">
			 현재 DB 구조는 STADIUMS.user_num으로 대표 심판 1명을 연결합니다.
			 심판 변경은 상단의 정보 수정 버튼에서 처리합니다.
		  </div>
        </article>

        <article class="as-panel">
          <div class="as-panel-head">
            <div>
              <div class="as-panel-kicker">STATUS CONTROL</div>
              <h2 class="as-panel-title">구장 상태 변경</h2>
            </div>
          </div>

          <div class="as-status-current">
            <span>현재 상태</span>
            <strong class="${stadium.statusBadgeClass}">
              <c:out value="${stadium.statusLabel}" />
            </strong>
            <em>모집/확정 경기: <fmt:formatNumber value="${stadium.activeFutureMatchCount}" />건</em>
          </div>

          <form class="as-status-form" method="post" action="${ctx}/adm/stadium/status.do">
            <input type="hidden" name="stadium_num" value="${stadium.stadiumNum}">

            <div class="form-group">
              <label class="bs-label" for="statusSelect">변경 상태 <span class="req">*</span></label>
              <select class="bs-select" id="statusSelect" name="status">
                <option value="1" <c:if test="${stadium.status == 1}">selected</c:if>>AVAILABLE</option>
                <option value="2" <c:if test="${stadium.status == 2}">selected</c:if>>SUSPENDED</option>
                <option value="3" <c:if test="${stadium.status == 3}">selected</c:if>>DELETED</option>
              </select>
              <div class="form-hint">DELETED는 모집중/확정 매치가 있으면 차단됩니다.</div>
            </div>

            <div class="form-group">
              <label class="bs-label" for="reason">변경 사유 <span class="req">*</span></label>
              <textarea class="bs-textarea as-reason" id="reason" name="reason"
                        placeholder="상태 변경 사유를 200자 이내로 입력하세요."></textarea>
            </div>

            <button class="bs-btn bs-btn-primary bs-btn-md" type="submit"
                    onclick="return confirm('구장 상태를 변경하시겠습니까?');">
              상태 변경 저장
            </button>
          </form>
        </article>

      </aside>
    </section>
  </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>