<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 심판 계정 관리" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-referees" />
<c:set var="pageCss"    value="admin-referee.css" />
<c:set var="pagingCss"  value="paging-util.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="arf-hero">
  <div>
    <div class="arf-eyebrow">ADM · REFEREE ACCOUNT</div>
    <h1 class="arf-title">REFEREE CONTROL</h1>
    <p class="arf-desc">
      심판 계정을 생성하고 ACTIVE / SUSPENDED / DELETED 상태를 관리합니다.
      미래 확정 경기가 있는 심판은 비활성화 전에 다른 심판으로 재배정해야 합니다.
    </p>
  </div>

  <div class="arf-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/dashboard.do">대시보드</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/referee/createForm.do">심판 계정 생성</a>
  </div>
</section>

<section class="arf-stat-grid">
  <a class="arf-stat-card" href="${ctx}/adm/referee/list.do">
    <span class="arf-stat-label">현재 검색 결과</span>
    <strong class="arf-stat-value"><fmt:formatNumber value="${count}" /></strong>
    <span class="arf-stat-sub">filtered rows</span>
  </a>

  <a class="arf-stat-card success" href="${ctx}/adm/referee/list.do?status=1">
    <span class="arf-stat-label">ACTIVE</span>
    <strong class="arf-stat-value"><fmt:formatNumber value="${activeCount}" /></strong>
    <span class="arf-stat-sub">정상 심판</span>
  </a>

  <a class="arf-stat-card warning" href="${ctx}/adm/referee/list.do?status=2">
    <span class="arf-stat-label">SUSPENDED</span>
    <strong class="arf-stat-value"><fmt:formatNumber value="${suspendedCount}" /></strong>
    <span class="arf-stat-sub">로그인 차단</span>
  </a>

  <a class="arf-stat-card danger" href="${ctx}/adm/referee/list.do?status=3">
    <span class="arf-stat-label">DELETED</span>
    <strong class="arf-stat-value"><fmt:formatNumber value="${deletedCount}" /></strong>
    <span class="arf-stat-sub">Soft Delete</span>
  </a>
</section>

<section class="arf-mini-strip">
  <span>미배정 ACTIVE 심판</span>
  <strong><fmt:formatNumber value="${unassignedCount}" />명</strong>
  <em>구장 관리 화면에서 담당 심판으로 배정할 수 있습니다.</em>
</section>

<section class="arf-filter-panel">
  <form class="arf-filter-form" action="${ctx}/adm/referee/list.do" method="get">
    <div class="arf-filter-row">
      <div class="form-group">
        <label class="bs-label" for="status">계정 상태</label>
        <select class="bs-select" id="status" name="status">
          <option value="">전체</option>
          <option value="1" <c:if test="${status eq '1'}">selected</c:if>>ACTIVE</option>
          <option value="2" <c:if test="${status eq '2'}">selected</c:if>>SUSPENDED</option>
          <option value="3" <c:if test="${status eq '3'}">selected</c:if>>DELETED</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="sort">정렬</label>
        <select class="bs-select" id="sort" name="sort">
          <option value="latest" <c:if test="${sort eq 'latest'}">selected</c:if>>생성일 최신순</option>
          <option value="login" <c:if test="${sort eq 'login'}">selected</c:if>>최근 로그인순</option>
          <option value="nickname" <c:if test="${sort eq 'nickname'}">selected</c:if>>닉네임순</option>
          <option value="status" <c:if test="${sort eq 'status'}">selected</c:if>>상태순</option>
        </select>
      </div>

      <div class="form-group arf-filter-keyword">
        <label class="bs-label" for="keyword">검색어</label>
        <input class="bs-input" type="text" id="keyword" name="keyword"
               value="${fn:escapeXml(keyword)}"
               placeholder="아이디, 닉네임, 이름, 이메일 검색">
      </div>

      <div class="arf-filter-actions">
        <button class="bs-btn bs-btn-primary bs-btn-md" type="submit">검색</button>
        <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/referee/list.do">초기화</a>
      </div>
    </div>
  </form>
</section>

<section class="arf-table-panel">
  <div class="arf-panel-head">
    <div>
      <div class="arf-panel-kicker">REFEREE LIST</div>
      <h2 class="arf-panel-title">심판 계정 목록</h2>
    </div>
    <span class="arf-panel-count">총 <fmt:formatNumber value="${count}" />명</span>
  </div>

  <c:choose>
    <c:when test="${empty refereeList}">
      <div class="arf-empty">
        <div class="arf-empty-icon">🧑‍⚖️</div>
        <div class="arf-empty-title">심판 계정이 없습니다.</div>
        <p class="arf-empty-desc">심판 계정 생성 버튼으로 새 REF 계정을 등록하세요.</p>
      </div>
    </c:when>

    <c:otherwise>
      <div class="arf-table">
        <div class="arf-thead">
          <div>No.</div>
          <div>심판</div>
          <div>상태</div>
          <div>소속 구장</div>
          <div>예정 경기</div>
          <div>기록</div>
          <div>최근 로그인</div>
          <div>상태 변경</div>
        </div>

        <c:forEach var="r" items="${refereeList}">
          <div class="arf-row">
            <div class="arf-cell arf-num">#<c:out value="${r.userNum}" /></div>

            <div class="arf-cell">
              <div class="arf-user">
                <div class="arf-avatar">REF</div>
                <div class="arf-user-body">
                  <div class="arf-user-name"><c:out value="${r.displayNickname}" /></div>
                  <div class="arf-user-id">@<c:out value="${r.displayLoginId}" /></div>
                  <div class="arf-user-email"><c:out value="${r.displayEmail}" /></div>
                </div>
              </div>
            </div>

            <div class="arf-cell">
              <span class="arf-status ${r.statusBadgeClass}">
                <span class="arf-dot"></span>
                <c:out value="${r.statusLabel}" />
              </span>
              <div class="arf-sub">정지 만료: <c:out value="${r.suspendedUntilLabel}" /></div>
            </div>

            <div class="arf-cell">
              <div class="arf-stadium-name"><c:out value="${r.displayAssignedStadiumNames}" /></div>
              <div class="arf-sub"><fmt:formatNumber value="${r.assignedStadiumCount}" />개 구장</div>
            </div>

            <div class="arf-cell">
              <div class="arf-count-main"><fmt:formatNumber value="${r.activeFutureMatchCount}" />건</div>
              <div class="arf-sub">모집/확정 미래 경기</div>
            </div>

            <div class="arf-cell">
              <div class="arf-count-main"><fmt:formatNumber value="${r.completedRecordCount}" /> 완료</div>
              <div class="arf-sub"><fmt:formatNumber value="${r.pendingRecordCount}" /> 미기록</div>
            </div>

            <div class="arf-cell arf-date">
              <c:choose>
                <c:when test="${not empty r.lastLoginAt}">
                  <fmt:formatDate value="${r.lastLoginAt}" pattern="yyyy.MM.dd" />
                </c:when>
                <c:otherwise>-</c:otherwise>
              </c:choose>
            </div>

            <div class="arf-cell">
              <c:choose>
                <c:when test="${r.status == 3}">
                  <span class="arf-disabled-text">삭제 완료</span>
                </c:when>

                <c:otherwise>
                  <details class="arf-status-box">
                    <summary>변경</summary>

                    <form method="post" action="${ctx}/adm/referee/status.do">
                      <input type="hidden" name="user_num" value="${r.userNum}">

                      <select class="bs-select" name="status">
                        <option value="1" <c:if test="${r.status == 1}">selected</c:if>>ACTIVE</option>
                        <option value="2" <c:if test="${r.status == 2}">selected</c:if>>SUSPENDED</option>
                        <option value="3">DELETED</option>
                      </select>

                      <textarea class="bs-textarea arf-reason"
                                name="reason"
                                maxlength="200"
                                placeholder="상태 변경 사유"></textarea>

                      <button class="bs-btn bs-btn-primary bs-btn-sm"
                              type="submit"
                              onclick="return confirm('심판 계정 상태를 변경하시겠습니까?');">
                        저장
                      </button>

                      <c:if test="${r.activeFutureMatchCount > 0}">
                        <div class="arf-warning">
                          미래 경기 배정이 있어 비활성화 전 재배정 필요
                        </div>
                      </c:if>
                    </form>
                  </details>
                </c:otherwise>
              </c:choose>
            </div>
          </div>
        </c:forEach>
      </div>

      <div class="arf-paging">
        ${pagingHtml}
      </div>
    </c:otherwise>
  </c:choose>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>