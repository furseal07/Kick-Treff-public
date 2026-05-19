<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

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
      <p>확정된 경기의 최종 점수를 입력하세요. 저장하면 경기는 경기완료 상태로 변경됩니다.</p>
    </div>
  </section>

  <section class="rr-card">

    <div class="rr-match-info">
      <div class="rr-title">
        경기 제목:<c:out value="${detail.match_title}" />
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
          onsubmit="return confirm('경기 결과를 저장하시겠습니까? 저장 후 경기완료 상태로 변경됩니다.');">

      <input type="hidden" name="match_num" value="${detail.match_num}">

      <div class="rr-score-row">

        <div class="rr-team-box">
          <div class="rr-logo">
            <c:choose>
              <c:when test="${not empty detail.home_photo}">
                <img src="${ctx}/upload/${detail.home_photo}" alt="홈팀 로고">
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

        <div class="rr-team-box">
          <div class="rr-logo">
            <c:choose>
              <c:when test="${not empty detail.away_photo}">
                <img src="${ctx}/upload/${detail.away_photo}" alt="어웨이팀 로고">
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

      <div class="rr-actions">
        <a href="${ctx}/ref/recordPending.do" class="rr-btn outline">취소</a>
        <button type="submit" class="rr-btn primary">결과 저장</button>
      </div>

    </form>

  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>