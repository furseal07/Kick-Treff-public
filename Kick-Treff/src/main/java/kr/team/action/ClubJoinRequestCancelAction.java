package kr.team.action;

import java.net.URLEncoder;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubJoinRequestDAO;
import kr.util.AuthUtil;

/**
 * 신청자 기준 클럽 가입 신청 취소 Action.
 *
 * URL:
 *   POST /user/team/applications/cancel.do
 *
 * 처리 조건:
 *   1. 로그인 상태여야 함
 *   2. 본인의 가입 신청 건이어야 함
 *   3. status = 1(PENDING) 상태여야 함
 *
 * 처리 결과:
 *   status = 4(CANCELED)
 *   processed_at = SYSDATE
 */
public class ClubJoinRequestCancelAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        /*
         * 1. 로그인 체크
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 2. GET 요청 차단
         *
         * 신청 취소는 데이터 변경 작업이므로 POST로만 처리한다.
         */
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return buildRedirect(request, "methodNotAllowed");
        }

        /*
         * 3. 파라미터 수집
         *
         * JSP에서 requestId로 보낼 예정이지만,
         * 혹시 request_id로 넘어와도 처리되도록 둘 다 허용한다.
         */
        int requestId = parseInt(request.getParameter("requestId"), 0);

        if (requestId <= 0) {
            requestId = parseInt(request.getParameter("request_id"), 0);
        }

        if (requestId <= 0) {
            return buildRedirect(request, "invalidRequest");
        }

        /*
         * 4. 취소 처리
         */
        ClubJoinRequestDAO dao = ClubJoinRequestDAO.getInstance();

        try {
            dao.cancelPendingRequest(userNum, requestId);
            return buildRedirect(request, "cancelSuccess");

        } catch (IllegalStateException e) {
            /*
             * DAO에서 CANCEL_NOT_ALLOWED를 던지는 경우:
             * - 이미 승인됨
             * - 이미 거절됨
             * - 이미 취소됨
             * - 본인 신청 건이 아님
             */
            if ("CANCEL_NOT_ALLOWED".equals(e.getMessage())) {
                return buildRedirect(request, "cancelNotAllowed");
            }

            e.printStackTrace();
            return buildRedirect(request, "cancelFailed");

        } catch (Exception e) {
            e.printStackTrace();
            return buildRedirect(request, "cancelFailed");
        }
    }

    private String buildRedirect(HttpServletRequest request, String result) throws Exception {
        StringBuilder sb = new StringBuilder();

        /*
         * 기존 목록 조건 유지
         */
        String status = trim(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        String page = trim(request.getParameter("page"));

        appendParam(sb, "status", status);
        appendParam(sb, "keyword", keyword);
        appendParam(sb, "page", page);
        appendParam(sb, "result", result);

        if (sb.length() == 0) {
            return "redirect:/user/team/applications.do";
        }

        return "redirect:/user/team/applications.do?" + sb.toString();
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