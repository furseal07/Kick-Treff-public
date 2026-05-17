package kr.users.action;

import java.io.File;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.users.dao.UserWithdrawalDAO;
import kr.util.AuthUtil;

/**
 * USR-MYP-03 회원 탈퇴 처리.
 *
 * URL: POST /user/mypage/withdraw.do
 */
public class UserWithdrawalAction implements Action {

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

        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return alert(request, "회원 탈퇴는 잘못된 접근 방식으로 처리할 수 없습니다.", "/user/mypage.do");
        }

        String passwd = trim(request.getParameter("passwd"));
        String confirmText = trim(request.getParameter("confirmText"));

        boolean confirmPolicy = isChecked(request.getParameter("confirmPolicy"));
        boolean confirmPrivacy = isChecked(request.getParameter("confirmPrivacy"));
        boolean confirmActiveMatches = isChecked(request.getParameter("confirmMatches"));

        if (passwd.length() == 0) {
            return alert(request, "현재 비밀번호를 입력해주세요.", "/user/mypage.do");
        }

        if (!confirmPolicy || !confirmPrivacy) {
            return alert(request, "회원 탈퇴 주의사항과 개인정보 마스킹 안내를 모두 확인해야 탈퇴할 수 있습니다.", "/user/mypage.do");
        }

        if (!"탈퇴합니다".equals(confirmText)) {
            return alert(request, "최종 확인 문구를 정확히 입력해주세요. 입력 문구: 탈퇴합니다", "/user/mypage.do");
        }

        UserWithdrawalDAO dao = UserWithdrawalDAO.getInstance();

        try {
            String oldProfileImage = dao.withdrawUser(userNum, passwd, confirmActiveMatches);

            deleteProfileImageFile(request, oldProfileImage);

            HttpSession session = request.getSession(false);

            if (session != null) {
                session.invalidate();
            }

            request.setAttribute("alertMsg", "회원 탈퇴가 완료되었습니다. 경기 기록은 보존되며 닉네임은 탈퇴회원으로 표시됩니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";

        } catch (IllegalStateException e) {
            return alert(request, toUserMessage(e.getMessage()), "/user/mypage.do");
        }
    }

    private String toUserMessage(String code) {
        if ("USER_NOT_FOUND".equals(code)) {
            return "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.";
        }

        if ("USER_NOT_ACTIVE".equals(code)) {
            return "정상 상태의 계정만 탈퇴할 수 있습니다.";
        }

        if ("REF_CANNOT_WITHDRAW".equals(code)) {
            return "심판 계정은 본인 탈퇴가 불가합니다. 관리자에게 비활성화를 요청해주세요.";
        }

        if ("ADMIN_CANNOT_WITHDRAW".equals(code)) {
            return "관리자 계정은 본인 탈퇴가 불가합니다.";
        }

        if ("PASSWORD_REQUIRED".equals(code)) {
            return "비밀번호를 입력해주세요.";
        }

        if ("PASSWORD_MISMATCH".equals(code)) {
            return "비밀번호가 올바르지 않습니다.";
        }

        if ("LEADER_CANNOT_WITHDRAW".equals(code)) {
            return "팀장은 팀장 권한을 양도하거나 팀을 해체한 후 탈퇴할 수 있습니다.";
        }

        if ("MATCH_CONFIRM_REQUIRED".equals(code)) {
            return "참석 확정된 예정/진행 매치가 있습니다. 참석 자동 취소 안내에 동의해야 탈퇴할 수 있습니다.";
        }

        if ("CLUB_LEAVE_FAILED".equals(code)) {
            return "소속 클럽 자동 탈퇴 처리 중 오류가 발생했습니다. 다시 시도해주세요.";
        }

        if ("WITHDRAW_FAILED".equals(code)) {
            return "회원 탈퇴 처리 중 오류가 발생했습니다. 다시 시도해주세요.";
        }

        return "회원 탈퇴 처리 중 오류가 발생했습니다.";
    }

    private String alert(HttpServletRequest request, String message, String redirectPath) {
        request.setAttribute("alertMsg", message);
        request.setAttribute("redirectUrl", request.getContextPath() + redirectPath);
        return "common/alert.jsp";
    }

    private boolean isChecked(String value) {
        if (value == null) {
            return false;
        }

        value = value.trim();

        return "Y".equalsIgnoreCase(value)
                || "true".equalsIgnoreCase(value)
                || "on".equalsIgnoreCase(value)
                || "1".equals(value);
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private void deleteProfileImageFile(HttpServletRequest request, String profileImage) {
        if (profileImage == null || profileImage.trim().length() == 0) {
            return;
        }

        if (!profileImage.startsWith("/uploads/profile/")) {
            return;
        }

        String realPath = request.getServletContext().getRealPath(profileImage);

        if (realPath == null) {
            return;
        }

        File file = new File(realPath);

        if (file.exists() && file.isFile()) {
            file.delete();
        }
    }
}