<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="경기 결과 기입" />
<c:set var="activeNav" value="match" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-pending" />
<c:set var="pageCss" value="ref-record-form.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="rr-page">

  <section class="rr-hero">
    <div>
      <div class="rr-eyebrow">MATCH RESULT RECORD</div>
      <h1>경기 결과 기입</h1>
      <p>경기 최종 점수와 참가 선수 개인 기록을 함께 입력하세요.</p>
    </div>
  </section>

  <section class="rr-card">

    <div class="rr-match-info">
      <div class="rr-title">
        경기 제목 : <c:out value="${detail.match_title}" />
      </div>

      <div class="rr-meta">
        <span>
          🗓 <fmt:formatDate value="${detail.res_date}" pattern="yyyy.MM.dd" />
        </span>

        <span>
          ⏱ ${fn:substring(detail.res_time, 0, 2)}:00 ~ ${fn:substring(detail.res_time, 2, 4)}:00
        </span>

        <span>
          📍 <c:out value="${detail.stadium_name}" />
        </span>
      </div>
    </div>

    <form method="post"
          action="${ctx}/ref/record.do"
          class="rr-form"
          onsubmit="return confirm('경기 결과와 선수 기록을 저장하시겠습니까? 저장 후 경기완료 상태로 변경됩니다.');">

      <input type="hidden" name="match_num" value="${detail.match_num}">

      <%-- 경기 점수 입력 --%>
      <div class="rr-score-row">

        <%-- 홈팀 --%>
        <div class="rr-team-box">
          <div class="rr-logo">
            <c:choose>
             <c:when test="${not empty detail.home_photo}">
  <c:choose>
    <c:when test="${fn:startsWith(detail.home_photo, 'http://') or fn:startsWith(detail.home_photo, 'https://')}">
      <c:set var="rrHomePhotoSrc" value="${detail.home_photo}" />
    </c:when>
    <c:when test="${fn:startsWith(detail.home_photo, '/')}">
      <c:set var="rrHomePhotoSrc" value="${ctx}${detail.home_photo}" />
    </c:when>
    <c:otherwise>
      <c:set var="rrHomePhotoSrc" value="${ctx}/upload/${detail.home_photo}" />
    </c:otherwise>
  </c:choose>
  <img src="${rrHomePhotoSrc}" alt="홈팀 로고"
       onerror="this.onerror=null; this.src='${ctx}/images/default-club.svg';">
</c:when>
              <c:otherwise>
                <span>H</span>
              </c:otherwise>
            </c:choose>
          </div>

          <strong>
            <c:out value="${detail.home_name}" />
          </strong>

          <input type="number"
                 name="home_score"
                 min="0"
                 max="99"
                 required
                 class="rr-score-input"
                 placeholder="0">
        </div>

        <div class="rr-vs">VS</div>

        <%-- 어웨이팀 --%>
        <div class="rr-team-box">
          <div class="rr-logo">
            <c:choose>
              <c:when test="${not empty detail.away_photo}">
  <c:choose>
    <c:when test="${fn:startsWith(detail.away_photo, 'http://') or fn:startsWith(detail.away_photo, 'https://')}">
      <c:set var="rrAwayPhotoSrc" value="${detail.away_photo}" />
    </c:when>
    <c:when test="${fn:startsWith(detail.away_photo, '/')}">
      <c:set var="rrAwayPhotoSrc" value="${ctx}${detail.away_photo}" />
    </c:when>
    <c:otherwise>
      <c:set var="rrAwayPhotoSrc" value="${ctx}/upload/${detail.away_photo}" />
    </c:otherwise>
  </c:choose>
  <img src="${rrAwayPhotoSrc}" alt="어웨이팀 로고"
       onerror="this.onerror=null; this.src='${ctx}/images/default-club.svg';">
</c:when>
              <c:otherwise>
                <span>A</span>
              </c:otherwise>
            </c:choose>
          </div>

          <strong>
            <c:choose>
              <c:when test="${empty detail.away_name}">
                상대팀 없음
              </c:when>
              <c:otherwise>
                <c:out value="${detail.away_name}" />
              </c:otherwise>
            </c:choose>
          </strong>

          <input type="number"
                 name="away_score"
                 min="0"
                 max="99"
                 required
                 class="rr-score-input"
                 placeholder="0">
        </div>

      </div>

      <div class="rr-help">
        <span>무승부일 경우 두 팀 점수를 동일하게 입력하면 됩니다.</span>
        <span>승리팀은 입력한 점수에 따라 자동으로 계산됩니다.</span>
      </div>

      <%-- 선수 개인 기록 입력 --%>
      <section class="rr-player-section">
        <div class="rr-player-head">
          <div>
            <div class="rr-eyebrow">PLAYER RECORDS</div>
            <h2>선수 개인 기록</h2>
          </div>
          <p>참가 확정 선수의 골, 도움, 경고, 퇴장을 입력하세요.</p>
        </div>

        <c:choose>
          <c:when test="${empty playerList}">
            <div class="rr-empty">
              참가 확정 선수가 없습니다.
            </div>
          </c:when>

          <c:otherwise>
		  <div class="rr-player-team-list">
		
		    <c:set var="prevClubName" value="" />
		
		    <c:forEach var="p" items="${playerList}" varStatus="st">
		
		      <%-- 클럽명이 바뀔 때마다 팀 헤더 출력 --%>
		      <c:if test="${st.first or prevClubName ne p.club_name}">
		        <div class="rr-team-record-head">
		          <div class="rr-team-record-title">
		            <c:choose>
		              <c:when test="${p.club_name eq detail.home_name}">
		                HOME TEAM
		              </c:when>
		              <c:when test="${p.club_name eq detail.away_name}">
		                AWAY TEAM
		              </c:when>
		              <c:otherwise>
		                TEAM
		              </c:otherwise>
		            </c:choose>
		          </div>
		
		          <strong>
		            <c:out value="${p.club_name}" />
		          </strong>
		        </div>
		
		        <div class="rr-record-table">
		          <div class="rr-record-header">
		            <div>선수</div>
		            <div>골</div>
		            <div>도움</div>
		            <div>경고</div>
		            <div>퇴장</div>
		          </div>
		        </div>
		      </c:if>
		
		      <div class="rr-record-row">
		
		        <input type="hidden" name="user_num" value="${p.user_num}">
		
		        <div class="rr-record-player">
		          <div class="rr-player-img">
		            <c:choose>
		             <c:when test="${not empty p.profile_image}">
  <c:choose>
    <c:when test="${fn:startsWith(p.profile_image, 'http://') or fn:startsWith(p.profile_image, 'https://')}">
      <c:set var="rrPlayerProfileSrc" value="${p.profile_image}" />
    </c:when>
    <c:when test="${fn:startsWith(p.profile_image, '/')}">
      <c:set var="rrPlayerProfileSrc" value="${ctx}${p.profile_image}" />
    </c:when>
    <c:otherwise>
      <c:set var="rrPlayerProfileSrc" value="${ctx}/upload/${p.profile_image}" />
    </c:otherwise>
  </c:choose>
  <img src="${rrPlayerProfileSrc}" alt="프로필"
       onerror="this.onerror=null; this.src='${ctx}/images/default-profile.svg';">
</c:when>
		              <c:otherwise>
		                <span>U</span>
		              </c:otherwise>
		            </c:choose>
		          </div>
		
		          <div class="rr-player-text">
		            <strong>
		              <c:out value="${p.name}" />
		            </strong>
		            <span>
		              <c:out value="${p.club_name}" />
		            </span>
		          </div>
		        </div>
		
		        <div class="rr-stat-box goal">
		          <input type="number"
		                 name="goal"
		                 value="${p.goal}"
		                 min="0"
		                 max="99"
		                 required>
		        </div>
		
		        <div class="rr-stat-box assist">
		          <input type="number"
		                 name="assist"
		                 value="${p.assist}"
		                 min="0"
		                 max="99"
		                 required>
		        </div>
		
		        <div class="rr-stat-box yellow">
		          <input type="number"
		                 name="yellow_cards"
		                 value="${p.yellow_cards}"
		                 min="0"
		                 max="99"
		                 required>
		        </div>
		
		        <div class="rr-stat-box red">
		          <input type="number"
		                 name="red_cards"
		                 value="${p.red_cards}"
		                 min="0"
		                 max="99"
		                 required>
		        </div>
		
		      </div>
		
		      <c:set var="prevClubName" value="${p.club_name}" />
		
		    </c:forEach>
		
		  </div>
		</c:otherwise>
        </c:choose>
      </section>

      <div class="rr-actions">
        <a href="${ctx}/ref/recordPending.do" class="rr-btn outline">취소</a>
        <button type="submit" class="rr-btn primary">경기 기록 저장</button>
      </div>

    </form>

  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>