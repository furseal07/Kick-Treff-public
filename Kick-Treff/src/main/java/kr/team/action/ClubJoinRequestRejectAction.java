package kr.team.action;

import java.net.URLEncoder;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubJoinRequestDAO;
import kr.util.AuthUtil;

/**
 * 클럽장 기준 가입 신청 거절 Action.
 *
 * URL 예정:
 *   POST /user/team/applications/reject.do
 *
 * 처리 조건:
 *   1. 로그인 상태
 *   2. 클럽장 권한
 *   3. 본인 팀에 들어온 신청 건
 *   4. PENDING 상태
 *
 * 거절 사유:
 *   선택 입력
 *   최대 200자
 */
public class ClubJoinRequestRejectAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        /*
         * 1. 로그인 체크
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int leaderUserNum = AuthUtil.getLoginUserNum(request);

        if (leaderUserNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 2. POST 요청만 허용
         */
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return buildRedirect(request, "methodNotAllowed");
        }

        /*
         * 3. 파라미터 수집
         */
        int requestId = parseInt(request.getParameter("requestId"), 0);

        if (requestId <= 0) {
            requestId = parseInt(request.getParameter("request_id"), 0);
        }

        if (requestId <= 0) {
            return buildRedirect(request, "invalidRequest");
        }

        String rejectReason = trim(request.getParameter("rejectReason"));

        if (rejectReason.length() == 0) {
            rejectReason = trim(request.getParameter("reject_reason"));
        }

        /*
         * 서버단 1차 검증.
         * DAO에서도 다시 검증한다.
         */
        if (rejectReason.length() > 200) {
            return buildRedirect(request, "rejectReasonTooLong");
        }

        /*
         * 4. 거절 처리
         */
        ClubJoinRequestDAO dao = ClubJoinRequestDAO.getInstance();

        try {
            dao.rejectJoinRequest(leaderUserNum, requestId, rejectReason);
            return buildRedirect(request, "rejectSuccess");

        } catch (IllegalStateException e) {
            String message = e.getMessage();

            if ("REQUEST_NOT_FOUND".equals(message)) {
                return buildRedirect(request, "requestNotFound");
            }

            if ("REQUEST_ALREADY_PROCESSED".equals(message)) {
                return buildRedirect(request, "alreadyProcessed");
            }

            e.printStackTrace();
            return buildRedirect(request, "rejectFailed");

        } catch (IllegalArgumentException e) {
            if ("REJECT_REASON_TOO_LONG".equals(e.getMessage())) {
                return buildRedirect(request, "rejectReasonTooLong");
            }

            e.printStackTrace();
            return buildRedirect(request, "rejectFailed");

        } catch (Exception e) {
            e.printStackTrace();
            return buildRedirect(request, "rejectFailed");
        }
    }

    private String buildRedirect(HttpServletRequest request, String result) throws Exception {
        StringBuilder sb = new StringBuilder();

        /*
         * 목록 필터 유지
         */
        String status = trim(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        String page = trim(request.getParameter("page"));

        appendParam(sb, "status", status);
        appendParam(sb, "keyword", keyword);
        appendParam(sb, "page", page);
        appendParam(sb, "result", result);

        if (sb.length() == 0) {
            return "redirect:/user/team/applications/manage.do";
        }

        return "redirect:/user/team/applications/manage.do?" + sb.toString();
    }

    private void appendParam(StringBuilder sb, String key, String value) throws Exception {
        if (value == null || value.trim().length() == 0) {
            return;
        }

        if (sb.length() > 0) {
            sb.append("&");
        }

        sb.append(URLEncoder.encode(key, "UTF-8"));
        sb.append("=");
        sb.append(URLEncoder.encode(value.trim(), "UTF-8"));
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
}