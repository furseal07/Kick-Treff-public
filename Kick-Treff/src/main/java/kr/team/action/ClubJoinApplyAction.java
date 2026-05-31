package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubJoinRequestDAO;
import kr.util.AuthUtil;

public class ClubJoinApplyAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        int clubNum = parseInt(request.getParameter("club_num"), 0);
        String requestMessage = trim(request.getParameter("requestMessage"));
        String returnUrl = trim(request.getParameter("returnUrl"));

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "잘못된 클럽 정보입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        if (requestMessage.length() > 200) {
            request.setAttribute("alertMsg", "가입 신청 메시지는 최대 200자까지 입력할 수 있습니다.");
            request.setAttribute("redirectUrl", buildRedirectUrl(request, returnUrl, clubNum));
            return "common/alert.jsp";
        }

        ClubJoinRequestDAO dao = ClubJoinRequestDAO.getInstance();

        try {
            dao.insertJoinRequest(userNum, clubNum, requestMessage);

            request.setAttribute("alertMsg", "가입 신청이 완료되었습니다. 팀장의 수락을 기다려주세요.");
            request.setAttribute("redirectUrl", buildRedirectUrl(request, returnUrl, clubNum));
            return "common/alert.jsp";

        } catch (IllegalArgumentException e) {
            request.setAttribute("alertMsg", "가입 신청 메시지는 최대 200자까지 입력할 수 있습니다.");
            request.setAttribute("redirectUrl", buildRedirectUrl(request, returnUrl, clubNum));
            return "common/alert.jsp";

        } catch (IllegalStateException e) {
            String msg;

            if ("ALREADY_HAS_CLUB".equals(e.getMessage())) {
                msg = "이미 소속된 팀이 있습니다.";
            } else if ("CLUB_NOT_FOUND".equals(e.getMessage())) {
                msg = "존재하지 않는 클럽입니다.";
            } else if ("CLUB_DISBANDED".equals(e.getMessage())) {
                msg = "해체된 클럽입니다.";
            } else if ("CLUB_NOT_RECRUITING".equals(e.getMessage())) {
                msg = "현재 모집중인 클럽이 아닙니다.";
            } else if ("CLUB_FULL".equals(e.getMessage())) {
                msg = "클럽 정원이 모두 찼습니다. 가입 신청할 수 없습니다.";
            } else if ("ALREADY_PENDING".equals(e.getMessage())) {
                msg = "이미 해당 클럽에 가입 신청 중입니다.";
            } else if ("KICKED_HISTORY".equals(e.getMessage())) {
                msg = "해당 팀에서 재가입이 제한되어 있습니다.";
            } else {
                msg = "가입 신청을 처리할 수 없습니다.";
            }

            request.setAttribute("alertMsg", msg);
            request.setAttribute("redirectUrl", buildRedirectUrl(request, returnUrl, clubNum));
            return "common/alert.jsp";
        }
    }

    private String buildRedirectUrl(HttpServletRequest request, String returnUrl, int clubNum) {
        String ctx = request.getContextPath();

        if (returnUrl != null && returnUrl.length() > 0) {
            if (returnUrl.startsWith(ctx)) {
                return returnUrl;
            }

            if (returnUrl.startsWith("/")) {
                return ctx + returnUrl;
            }
        }

        return ctx + "/user/team/detail.do?club_num=" + clubNum;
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