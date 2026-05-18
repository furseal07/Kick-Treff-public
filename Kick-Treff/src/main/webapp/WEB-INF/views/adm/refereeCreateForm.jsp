<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 심판 계정 생성" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-referees" />
<c:set var="pageCss"    value="admin-referee.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<section class="arf-hero arf-hero--create">
  <div>
    <div class="arf-eyebrow">ADM · CREATE REFEREE</div>
    <h1 class="arf-title">CREATE REFEREE</h1>
    <p class="arf-desc">
      관리자 전용 REF 계정을 생성합니다.
      생성된 계정의 초기 비밀번호는 이 화면에서 1회만 표시되므로 반드시 기록하세요.
    </p>
  </div>

  <div class="arf-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/referee/list.do">심판 목록</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/stadium/list.do">구장 관리</a>
  </div>
</section>

<c:if test="${not empty errorMsg}">
  <div class="arf-form-alert danger">
    <strong>입력 오류</strong>
    <span><c:out value="${errorMsg}" /></span>
  </div>
</c:if>

<c:if test="${not empty createdUserNum}">
  <section class="arf-created-box">
    <div class="arf-created-head">
      <div>
        <div class="arf-panel-kicker">ONE-TIME DISPLAY</div>
        <h2 class="arf-panel-title">심판 계정 생성 완료</h2>
      </div>
      <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/referee/list.do">목록 확인</a>
    </div>

    <div class="arf-created-grid">
      <div>
        <span>REF 번호</span>
        <strong>#<c:out value="${createdUserNum}" /></strong>
      </div>
      <div>
        <span>아이디</span>
        <strong><c:out value="${createdLoginId}" /></strong>
      </div>
      <div>
        <span>닉네임</span>
        <strong><c:out value="${createdNickname}" /></strong>
      </div>
      <div>
        <span>초기 비밀번호</span>
        <strong class="arf-password"><c:out value="${createdInitialPassword}" /></strong>
      </div>
    </div>

    <p class="arf-created-note">
      이 초기 비밀번호는 DB에 BCrypt 해시로 저장되었습니다. 관리자 화면에서는 다시 확인할 수 없습니다.
    </p>
  </section>
</c:if>

<section class="arf-form-layout">
  <form class="arf-create-form" method="post" action="${ctx}/adm/referee/create.do">

    <article class="arf-panel">
      <div class="arf-panel-head">
        <div>
          <div class="arf-panel-kicker">LOGIN ACCOUNT</div>
          <h2 class="arf-panel-title">계정 정보</h2>
        </div>
      </div>

      <div class="arf-form-grid">
        <div class="form-group">
          <label class="bs-label" for="loginId">아이디 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="loginId"
                 name="loginId"
                 value="${fn:escapeXml(referee.loginId)}"
                 maxlength="20"
                 placeholder="예: ref_song">
          <div class="form-hint">영문, 숫자, 언더바 4~20자</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="initialPassword">초기 비밀번호 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="initialPassword"
                 name="initialPassword"
                 placeholder="예: Referee123!"
                 maxlength="50">
          <div class="form-hint">8자 이상, 영문+숫자+특수문자 조합</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="name">이름 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="name"
                 name="name"
                 value="${fn:escapeXml(referee.name)}"
                 maxlength="50"
                 placeholder="예: 송민호">
        </div>

        <div class="form-group">
          <label class="bs-label" for="nickname">닉네임 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="nickname"
                 name="nickname"
                 value="${fn:escapeXml(referee.nickname)}"
                 maxlength="30"
                 placeholder="예: 잠실심판">
        </div>
      </div>
    </article>

    <article class="arf-panel">
      <div class="arf-panel-head">
        <div>
          <div class="arf-panel-kicker">PROFILE</div>
          <h2 class="arf-panel-title">기본 정보</h2>
        </div>
      </div>

      <div class="arf-form-grid">
        <div class="form-group">
          <label class="bs-label" for="email">이메일 <span class="req">*</span></label>
          <input class="bs-input"
                 type="email"
                 id="email"
                 name="email"
                 value="${fn:escapeXml(referee.email)}"
                 maxlength="100"
                 placeholder="예: referee@kicktreff.test">
        </div>

        <div class="form-group">
          <label class="bs-label" for="phone">전화번호 <span class="req">*</span></label>
          <input class="bs-input"
                 type="text"
                 id="phone"
                 name="phone"
                 value="${fn:escapeXml(referee.phone)}"
                 maxlength="15"
                 placeholder="예: 010-3333-0001">
        </div>

        <div class="form-group">
          <label class="bs-label" for="gender">성별</label>
          <select class="bs-select" id="gender" name="gender">
            <option value="1" <c:if test="${referee.gender == 1}">selected</c:if>>남자</option>
            <option value="2" <c:if test="${referee.gender == 2}">selected</c:if>>여자</option>
          </select>
        </div>

        <div class="form-group">
          <label class="bs-label" for="birthDate">생년월일</label>
          <input class="bs-input"
                 type="date"
                 id="birthDate"
                 name="birthDate"
                 value="${referee.birthDate}">
        </div>

        <div class="form-group">
          <label class="bs-label" for="careerYears">심판 경력</label>
          <input class="bs-input"
                 type="number"
                 id="careerYears"
                 name="careerYears"
                 value="0"
                 min="0"
                 max="60">
          <div class="form-hint">현재 DB에는 별도 경력 컬럼이 없어 메모 형태로 저장합니다.</div>
        </div>

        <div class="form-group">
          <label class="bs-label" for="zipcode">우편번호</label>
          <input class="bs-input"
                 type="text"
                 id="zipcode"
                 name="zipcode"
                 value="${fn:escapeXml(referee.displayZipcode)}"
                 maxlength="5">
        </div>

        <div class="form-group arf-form-wide">
          <label class="bs-label" for="addressBasic">주소 메모</label>
          <input class="bs-input"
                 type="text"
                 id="addressBasic"
                 name="addressBasic"
                 value="${fn:escapeXml(referee.displayAddressBasic)}"
                 maxlength="200">
        </div>
      </div>
    </article>

    <article class="arf-panel">
      <div class="arf-panel-head">
        <div>
          <div class="arf-panel-kicker">STADIUM ASSIGNMENT</div>
          <h2 class="arf-panel-title">구장 배정</h2>
        </div>
      </div>

      <div class="arf-form-grid">
        <div class="form-group arf-form-wide">
          <label class="bs-label" for="stadiumNum">배정 구장</label>
          <select class="bs-select" id="stadiumNum" name="stadiumNum">
            <option value="0">미배정으로 생성</option>
            <c:forEach var="s" items="${stadiumOptions}">
              <option value="${s.stadiumNum}"
                <c:if test="${selectedStadiumNum == s.stadiumNum}">selected</c:if>>
                <c:out value="${s.name}" />
                <c:choose>
                  <c:when test="${not empty s.refNickname}">
                    - 현재 담당: <c:out value="${s.refNickname}" />
                  </c:when>
                  <c:otherwise>
                    - 현재 담당 없음
                  </c:otherwise>
                </c:choose>
              </option>
            </c:forEach>
          </select>
          <div class="form-hint">
            선택한 구장에 기존 심판이 있으면 새 심판으로 교체되고, 미래 예약/모집·확정 매치의 ref_num도 함께 변경됩니다.
          </div>
        </div>
      </div>
    </article>

    <div class="arf-form-actions">
      <button class="bs-btn bs-btn-primary bs-btn-md" type="submit"
              onclick="return confirm('심판 계정을 생성하시겠습니까?');">
        심판 계정 생성
      </button>
      <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/referee/list.do">취소</a>
    </div>

  </form>

  <aside class="arf-form-side">
    <article class="arf-panel">
      <div class="arf-panel-head">
        <div>
          <div class="arf-panel-kicker">GUIDE</div>
          <h2 class="arf-panel-title">생성 기준</h2>
        </div>
      </div>

      <div class="arf-guide-list">
        <div>
          <strong>Role</strong>
          <span>생성 계정은 자동으로 REF 권한입니다.</span>
        </div>
        <div>
          <strong>Status</strong>
          <span>초기 상태는 ACTIVE입니다.</span>
        </div>
        <div>
          <strong>Password</strong>
          <span>BCrypt 해시로 저장됩니다. 평문 저장 금지.</span>
        </div>
        <div>
          <strong>Stadium</strong>
          <span>선택 배정 시 구장 담당 심판이 즉시 변경됩니다.</span>
        </div>
      </div>
    </article>
  </aside>
</section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>