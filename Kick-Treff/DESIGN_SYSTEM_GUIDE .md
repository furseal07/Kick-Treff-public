# 🎨 KICK-TREFF 디자인 시스템 사용 가이드 (v2)

> 새 페이지 만들 때 이 문서대로 하면 모든 페이지의 톤이 일치합니다.

## 📁 파일 위치 한눈에

```
src/main/webapp/
├── css/
│   ├── base.css           ← 디자인 토큰(변수) + 리셋
│   ├── layout.css         ← 네비/티커/페이지헤더/푸터
│   ├── components.css     ← 버튼·폼·배지·카드·알림·테이블·페이저
│   └── pages/             ← 페이지 고유 CSS는 여기 (필요시만)
│       └── README.md
├── js/                    ← 페이지 고유 JS는 여기 (필요시만)
└── WEB-INF/views/
    ├── common/
    │   ├── header.jsp     ← 모든 페이지 상단 공통
    │   └── footer.jsp     ← 모든 페이지 하단 공통
    ├── com/               ← 공통 도메인 (인증·메인) JSP
    ├── usr/               ← 사용자 도메인 JSP
    ├── ldr/               ← 클럽장 도메인 JSP
    ├── ref/               ← 심판 도메인 JSP
    └── adm/               ← 관리자 도메인 JSP
```

## 🚀 새 페이지 만드는 5단계

### STEP 1. JSP 파일 위치 정하기

요구사항 ID의 ROLE 코드 기준:
- `COM-AUTH-01.01` → `views/com/login.jsp`
- `USR-MAIN-01.01` → `views/usr/dashboard.jsp`
- `LDR-TEAM-01.01` → `views/ldr/team-create.jsp`

### STEP 2. JSP 파일 작성 (이 템플릿 복붙)

```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%-- 페이지 메타 정보 --%>
<c:set var="pageTitle" value="페이지 제목" />
<c:set var="activeNav" value="match" />  <%-- home/about/match/team/rank/community --%>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- 페이지 헤더 (큰 제목) --%>
  <div class="pg-header">
    <div class="pg-eyebrow">USR-XXX-XX · 화면명</div>
    <h1 class="pg-title">PAGE <span class="invert">TITLE</span></h1>
    <p class="pg-desc">페이지 설명</p>
  </div>

  <%-- 본문 --%>
  ...

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
```

### STEP 3. Controller 만들기

```java
package com.kicktreff.controller.usr;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/dashboard")
public class DashboardController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // TODO: 필요한 데이터를 request에 담기
        // req.setAttribute("user", userService.getCurrentUser(req));

        req.getRequestDispatcher("/WEB-INF/views/usr/dashboard.jsp")
           .forward(req, resp);
    }
}
```

### STEP 4. 본문에 공통 컴포넌트 사용

자주 쓰는 클래스 치트시트 (전체는 `components.css` 참고):

|     용도      |        클래스        |

|    주요 버튼   | `bs-btn bs-btn-primary bs-btn-md` |
|    보조 버튼   | `bs-btn bs-btn-outline-white bs-btn-sm` |
|    위험 버튼   | `bs-btn bs-btn-danger bs-btn-sm` |
|      입력     | `bs-input` |
|    셀렉트      | `bs-select` |
|     라벨      | `bs-label` (필수표시: `<span class="req">*</span>`) |
|  매치 상태 배지   | `bs-badge badge-recruiting/confirmed/completed/canceled` |
|    티어 배지     | `tier-badge tier-bronze/silver/gold/platinum/diamond` |
| 권한 배지 | `role-badge role-usr/ldr/ref/adm` |
| 정보 알림 | `bs-alert bs-alert-info` (success/warning/danger) |
| 빈 상태 | `bs-empty` (요구사항: "OO이 없습니다" 메시지) |
| 페이지네이션 | `bs-pager` + `bs-page-btn` (요구사항: 페이징 20건) |
| 통계 카드 | `stat-grid` + `stat-card` |
| 테이블 | `bs-table` (랭킹·관리자 목록 등) |

### STEP 5. 톰캣 재시작 → 브라우저 확인

URL: `http://localhost:8080/Kick-Treff/{servlet에 지정한 경로}`

---

## ⚙️ JSP 맨 위에서 설정 가능한 변수들

`<c:set>`으로 헤더 동작을 컨트롤할 수 있습니다.

| 변수명 | 타입 | 기본값 | 설명 |
|---|---|---|---|
| `pageTitle` | String | `KICK-TREFF` | 브라우저 탭 제목 |
| `activeNav` | String | (없음) | 현재 메뉴 highlight (`home`/`about`/`match`/`team`/`rank`/`community`) |
| `ticker` | Boolean | `true` | 티커 표시 여부 (아래 정책 참고) |
| `pageCss` | String | (없음) | 페이지 전용 CSS 파일명 (예: `dashboard.css`) |
| `pageJs` | String | (없음) | 페이지 전용 JS 파일명 (예: `dashboard.js`) |
| `mainNarrow` | Boolean | `false` | 본문 최대 너비 좁게 (720px) — 로그인·회원가입 등 폼 페이지 |

---

## 📺 티커 표시 정책 (중요!)

**팀 합의 사항**: 아래 페이지에서는 **티커를 숨깁니다**.

| 페이지 종류 | 티커 |
|---|---|
| 메인(COM-MAIN, 비로그인) | ✅ 표시 (기본값) |
| 매치 목록·팀 목록·랭킹·커뮤니티 등 | ✅ 표시 (기본값) |
| **사용자 대시보드(USR-MAIN)** | ❌ **숨김** |
| **심판 대시보드(REF-MAIN)** | ❌ **숨김** |
| **관리자 페이지(ADM-*)** | ❌ **숨김** |

### 티커 숨기는 방법

JSP 맨 위에 한 줄 추가:

```jsp
<c:set var="pageTitle" value="대시보드" />
<c:set var="activeNav" value="home" />
<c:set var="ticker" value="${false}" />   <%-- ← 이 줄 추가 --%>

<%@ include file="/WEB-INF/views/common/header.jsp" %>
```

⚠️ **주의**: 반드시 `value="${false}"` 형태로! `value="false"`는 문자열로 인식돼서 안 통합니다.

---

## ⚠️ 절대 하면 안 되는 것

### 1. 색상 하드코딩 금지

```css
/* ❌ 안 됨 */
background: #C9FF00;
color: #FFFFFF;

/* ✅ 좋아 */
background: var(--bs-lime);
color: var(--bs-white);
```

### 2. JSP를 직접 호출 금지

```
❌ http://localhost:8080/Kick-Treff/WEB-INF/views/...
✅ http://localhost:8080/Kick-Treff/{servlet-url}
```

브라우저는 항상 Controller(Servlet)를 거쳐서 JSP에 도달합니다.

### 3. 공통 CSS 파일 임의 수정 금지

`base.css`, `layout.css`, `components.css`는 **PR 필수**.
혼자 직접 푸시하지 마세요.

### 4. 페이지 고유 CSS는 prefix 필수

```css
/* ❌ 안 됨 (다른 페이지와 충돌 가능) */
.title { ... }
.filter { ... }

/* ✅ 좋아 */
.dashboard-title { ... }
.match-list-filter { ... }
```

### 5. 대시보드/관리자 페이지에서 티커 숨기는 거 까먹지 말기!

위 정책표 참고. `<c:set var="ticker" value="${false}" />` 한 줄 빠뜨리면 안 됩니다.

---

## 🎨 컬러 변수 빠른 참조

| 용도 | 변수 |
|---|---|
| 메인 액센트 | `--bs-lime` (#C9FF00) |
| 페이지 배경 | `--bs-page` (#0D0D0D) |
| 카드 배경 | `--bs-black-90` (#111111) |
| 진한 카드 배경 | `--bs-black-80` (#1A1A1A) |
| 본문 글자 | `--bs-white` |
| 보조 글자 | `--bs-gray-60` (#AAAAAA) |
| 흐린 글자 | `--bs-gray-80` (#888888) |
| 비활성 글자 | `--bs-black-40` (#484848) |
| 테두리 | `--bs-border` (#2E2E2E) |
| 강조 테두리 | `--bs-border-hi` (#484848) |
| 성공/모집중 | `--bs-green` / `--bs-blue` |
| 경고 | `--bs-amber` |
| 위험/오류 | `--bs-red` |

전체 변수는 `base.css` 참고.

---

## ❓ 막힐 때

### Q. 새 컴포넌트가 필요한데 components.css에 없어요
1. 일단 `pages/{내페이지}.css`에 임시로 작성
2. 다른 페이지에서도 쓸 거면 PR로 `components.css`에 옮기기 제안

### Q. 색상이 부족해요
1. 새 색상 정의 PR로 제안 (`base.css` 수정)
2. 임의로 추가 금지 (모든 색은 `base.css` :root에서만 정의)

### Q. 한글 폰트가 좀 이상해요
헤더 JSP에 Pretendard 추가 필요. 팀장과 상의.

### Q. 대시보드 만들었는데 티커가 그대로 떠요
`<c:set var="ticker" value="${false}" />` 한 줄 빠진 거 확인!
`${false}` 처럼 `${ }` 안에 false 들어가야 합니다.

---

## 📖 참고

- 디자인 시스템 원본: 프로젝트에 첨부된 `kicktreff-bold-street.html`
- 컴포넌트 데모: `webapp/WEB-INF/views/test/hello.jsp` 페이지에서 확인 가능
- 화면정의서: 프로젝트 첨부 파일 참고
