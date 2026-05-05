<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-TEAM-CREATE · createForm.jsp
   클럽 생성 폼 (URL: /usr/team/createForm.do, GET)

   필드 (DB clubs 테이블 기준):
     - name       : 클럽명 *
     - region     : 활동 지역 *
     - descri     : 클럽 소개 *
     - max_number : 인원 제한 *
     - photo      : 로고 경로 (텍스트)

   ※ 깡통 단계: 폼만 보여주기. action 속성은 일단 미연결.
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="클럽 생성" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-create" />
<c:set var="pageCss"    value="club-create.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- 페이지 헤더 --%>
  <div class="pg-header">
    <div class="pg-eyebrow">USR · TEAM · CREATE</div>
    <h1 class="pg-title">CREATE <span class="invert">CLUB</span></h1>
    <p class="pg-desc">좋은 팀명과 매력적인 소개로 새로운 클럽을 만들어 보세요.</p>
  </div>

  <%-- 폼 --%>
  <form class="cc-form" method="post" action="${ctx}/usr/team/create.do">

    <%-- ══ 기본 정보 ══ --%>
    <section class="cc-panel">
      <div class="cc-panel-head">
        <div class="cc-panel-title">기본 정보</div>
      </div>
      <div class="cc-panel-body">

        <div class="cc-field">
          <label class="cc-label" for="name">
            클럽명 <span class="cc-req">*</span>
          </label>
          <input class="cc-input" type="text" id="name" name="name"
                 placeholder="클럽명을 입력하세요"
                 maxlength="50" required>
          <div class="cc-help">2~50자 이내</div>
        </div>

        <div class="cc-field">
          <label class="cc-label" for="region">
            활동 지역 <span class="cc-req">*</span>
          </label>
          <select class="cc-select" id="region" name="region" required>
            <option value="">지역 선택</option>
            <option value="서울 강남구">서울 강남구</option>
            <option value="서울 마포구">서울 마포구</option>
            <option value="서울 송파구">서울 송파구</option>
            <option value="서울 용산구">서울 용산구</option>
            <option value="서울 종로구">서울 종로구</option>
            <option value="경기 성남시">경기 성남시</option>
            <option value="경기 수원시">경기 수원시</option>
            <option value="경기 고양시">경기 고양시</option>
            <option value="인천 연수구">인천 연수구</option>
          </select>
          <div class="cc-help">주로 활동하는 지역을 선택해주세요</div>
        </div>

        <div class="cc-field">
          <label class="cc-label" for="descri">
            클럽 소개 <span class="cc-req">*</span>
          </label>
          <textarea class="cc-textarea" id="descri" name="descri"
                    placeholder="클럽에 대해 자유롭게 소개해주세요.&#10;팀 분위기, 목표, 활동 방식 등을 작성하면 좋아요!"
                    maxlength="4000" rows="6" required></textarea>
          <div class="cc-help">최대 4000자</div>
        </div>

        <div class="cc-field">
          <label class="cc-label" for="max_number">
            인원 제한 <span class="cc-req">*</span>
          </label>
          <select class="cc-select" id="max_number" name="max_number" required>
            <option value="">인원 선택</option>
            <option value="10">10명</option>
            <option value="15">15명</option>
            <option value="20" selected>20명</option>
            <option value="25">25명</option>
            <option value="30">30명</option>
            <option value="50">50명</option>
          </select>
        </div>

      </div>
    </section>

    <%-- ══ 클럽 로고 ══ --%>
    <section class="cc-panel">
      <div class="cc-panel-head">
        <div class="cc-panel-title">클럽 로고</div>
      </div>
      <div class="cc-panel-body">

        <div class="cc-field">
          <label class="cc-label" for="photo">로고 이미지 URL</label>
          <input class="cc-input" type="text" id="photo" name="photo"
                 placeholder="https://example.com/logo.png"
                 maxlength="400">
          <div class="cc-help">이미지 URL을 입력하세요. 비워두면 기본 로고가 사용됩니다.</div>
        </div>

      </div>
    </section>

    <%-- 액션 버튼 --%>
    <div class="cc-actions">
      <button type="button" class="cc-btn cc-btn-cancel"
              onclick="location.href='${ctx}/com/team/list.do'">
        취소
      </button>
      <button type="submit" class="cc-btn cc-btn-submit">
        클럽 생성 <span class="arrow">→</span>
      </button>
    </div>

  </form>

  <%-- 안내 문구 --%>
  <div class="cc-notice">
    <div class="cc-notice-title">💡 클럽 생성 안내</div>
    <ul class="cc-notice-list">
      <li>클럽을 생성하면 자동으로 <strong>클럽장(LDR)</strong> 권한이 부여됩니다.</li>
      <li>1인 1팀 정책이 적용되어 있어 이미 다른 클럽에 소속된 경우 새 클럽을 만들 수 없습니다.</li>
      <li>클럽명은 다른 클럽과 중복될 수 없습니다.</li>
    </ul>
  </div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
