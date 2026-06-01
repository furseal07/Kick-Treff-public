<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="내 경기 목록" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-matches" />
<c:set var="pageCss" value="ref-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ref-dashboard-page">

  <section class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">REFEREE MATCHES</div>
        <h2 class="rd-section-title">내 경기 목록</h2>
      </div>
      <p class="rd-section-sub">
        내가 심판으로 배정된 경기 목록입니다.
      </p>
    </div>

    <%-- 조회 필터 --%>
    <div class="rd-filter-tabs">
      <a href="${ctx}/ref/refMatchesList.do"
         class="rd-filter-tab ${empty recordFilter ? 'on' : ''}">
        전체
      </a>

      <a href="${ctx}/ref/refMatchesList.do?recordFilter=scheduled"
         class="rd-filter-tab ${recordFilter == 'scheduled' ? 'on' : ''}">
        예정된 경기
      </a>

      <a href="${ctx}/ref/refMatchesList.do?recordFilter=confirmed"
         class="rd-filter-tab ${recordFilter == 'confirmed' ? 'on' : ''}">
        확정된 경기
      </a>

      <a href="${ctx}/ref/refMatchesList.do?recordFilter=done"
         class="rd-filter-tab ${recordFilter == 'done' ? 'on' : ''}">
        경기 종료 경기
      </a>

      <a href="${ctx}/ref/refMatchesList.do?recordFilter=cancelled"
         class="rd-filter-tab ${recordFilter == 'cancelled' ? 'on' : ''}">
        취소된 경기
      </a>
    </div>

    <c:choose>
      <c:when test="${empty list}">
        <div class="rd-empty">
          <div class="rd-empty-icon">🧾</div>
          <div class="rd-empty-title">조회된 경기가 없습니다</div>
          <p>조건에 맞는 심판 배정 경기가 없습니다.</p>
        </div>
      </c:when>

      <c:otherwise>
        <div class="rd-match-list">
          <c:forEach var="m" items="${list}">

            <div class="rd-match-card">

              <div class="rd-match-date">
                <strong>
                  <fmt:formatDate value="${m.res_date}" pattern="MM.dd" />
                </strong>
                <span>
                  <c:choose>
                    <c:when test="${m.status == 1}">예정</c:when>
                    <c:when test="${m.status == 2}">확정</c:when>
                    <c:when test="${m.status == 3}">완료</c:when>
                    <c:when test="${m.status == 4}">취소</c:when>
                  </c:choose>
                </span>
              </div>

              <div class="rd-match-main">
                <div class="rd-match-title">
                  <c:out value="${m.match_title}" />
                </div>

                <div class="rd-match-teams">
                  <c:out value="${m.home_name}" />
                  <span>VS</span>
                  <c:choose>
                    <c:when test="${empty m.away_name}">
                      상대팀 미정
                    </c:when>
                    <c:otherwise>
                      <c:out value="${m.away_name}" />
                    </c:otherwise>
                  </c:choose>
                </div>

                <div class="rd-match-meta">
                  <span>
                    ⏱ ${fn:substring(m.res_time, 0, 2)}:00 ~ ${fn:substring(m.res_time, 2, 4)}:00
                  </span>

                  <span>
                    📍 <c:out value="${m.stadiumName}" />
                  </span>

                  <span>
                    <c:choose>
                      <c:when test="${m.s_type == 1}">축구</c:when>
                      <c:when test="${m.s_type == 2}">풋살</c:when>
                    </c:choose>
                  </span>

                  <span>
                    <c:choose>
                      <c:when test="${m.tier == 1}">Bronze</c:when>
                      <c:when test="${m.tier == 2}">Silver</c:when>
                      <c:when test="${m.tier == 3}">Gold</c:when>
                      <c:when test="${m.tier == 4}">Platinum</c:when>
                      <c:when test="${m.tier == 5}">Diamond</c:when>
                    </c:choose>
                  </span>
                </div>
              </div>

				<div class="rd-match-action ${m.status == 3 ? 'rd-match-action-result' : ''}">
				  <c:choose>
				
				    <%-- 취소 경기 --%>
				    <c:when test="${m.status == 4}">
				      <span class="rd-action-badge danger">
				        취소된 경기
				      </span>
				    </c:when>
				
				    <%-- 경기 완료: 점수 왼쪽 / 버튼 오른쪽 --%>
				    <c:when test="${m.status == 3}">
				      <div class="rd-result-layout">
				
				        <div class="rd-score-panel">
				          <span class="rd-score-label">경기 점수</span>
				          <strong class="rd-score-value">
				            <c:out value="${m.home_score}" />
				            <span>:</span>
				            <c:out value="${m.away_score}" />
				          </strong>
				        </div>
				
				        <div class="rd-result-buttons">
				          <a class="rd-action-badge urgent rd-result-btn"
				             href="${ctx}/ref/recordUpdateForm.do?match_num=${m.match_num}">
				            결과 수정
				          </a>
				
				          <a class="rd-action-badge rd-result-btn rd-detail-btn"
				             href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				            상세 보기
				          </a>
				        </div>
				
				      </div>
				    </c:when>
				
				    <%-- 확정 + 경기시간 지남 + 결과 없음 --%>
				    <c:when test="${m.can_record == 1}">
				      <a class="rd-action-badge urgent"
				         href="${ctx}/ref/recordForm.do?match_num=${m.match_num}">
				        경기결과 작성 →
				      </a>
				    </c:when>
				
				    <%-- 확정이지만 아직 시간 안 지남 --%>
				    <c:when test="${m.status == 2}">
				      <span class="rd-action-badge info">
				        아직 경기가 끝나지 않았습니다
				      </span>
				    </c:when>
				
				    <%-- 모집중/예정 --%>
				    <c:when test="${m.status == 1}">
				      <span class="rd-action-badge">
				        경기 확정 전
				      </span>
				    </c:when>
				
				  </c:choose>
				
				  <%-- 완료 경기에서는 상세 보기 버튼을 rd-result-layout 안에서 출력하므로 중복 출력 방지 --%>
				  <c:if test="${m.status != 3}">
				    <a class="rd-action-badge"
				       href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
				      상세 보기
				    </a>
				  </c:if>
				</div>

            </div>

          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>