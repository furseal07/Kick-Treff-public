package kr.community.util;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

public final class CommunityImageUtil {

    private static final String UPLOAD_PATH = "/upload/community";
    public static final long MAX_IMAGE_SIZE = 5L * 1024 * 1024;
    public static final int MAX_IMAGE_COUNT = 3;

    private CommunityImageUtil() {}

    public static String uploadImage(HttpServletRequest request, String paramName)
            throws IOException, ServletException {

        Part part = request.getPart(paramName);

        if (isEmptyPart(part)) {
            return null;
        }

        validateImage(part);

        File uploadDir = getUploadDirectory(request);

        String originalName = getSubmittedFileName(part);
        String extension = getExtension(originalName);
        String saveName = UUID.randomUUID().toString() + "." + extension;

        File saveFile = new File(uploadDir, saveName);

        part.write(saveFile.getAbsolutePath());

        return saveName;
    }

    public static void removeImage(HttpServletRequest request, String fileName) {
        if (!hasText(fileName)) {
            return;
        }

        String safeName = normalizeFileName(fileName);

        if (!hasText(safeName)) {
            return;
        }

        try {
            File uploadDir = getUploadDirectory(request);
            File targetFile = new File(uploadDir, safeName);

            String uploadPath = uploadDir.getCanonicalPath();
            String targetPath = targetFile.getCanonicalPath();

            if (!targetPath.startsWith(uploadPath)) {
                return;
            }

            if (targetFile.exists() && targetFile.isFile()) {
                targetFile.delete();
            }

        } catch (Exception e) {
            // 파일 삭제 실패가 게시글 수정 실패로 이어지지 않도록 무시
        }
    }

    public static void removeImages(HttpServletRequest request, String[] imageNames) {
        if (imageNames == null) {
            return;
        }

        for (String imageName : imageNames) {
            removeImage(request, imageName);
        }
    }

    public static void removeReplacedOrDeletedImages(
            HttpServletRequest request,
            String[] oldImages,
            String[] finalImages) {

        if (oldImages == null) {
            return;
        }

        for (int i = 0; i < oldImages.length; i++) {
            String oldImage = getArrayValue(oldImages, i);
            String finalImage = getArrayValue(finalImages, i);

            if (hasText(oldImage) && !oldImage.equals(finalImage)) {
                removeImage(request, oldImage);
            }
        }
    }

    public static String makeFinalImageName(
            String oldImage,
            String newImage,
            boolean deleteChecked) {

        if (hasText(newImage)) {
            return newImage;
        }

        if (deleteChecked) {
            return null;
        }

        return oldImage;
    }

    public static boolean isDeleteChecked(HttpServletRequest request, String paramName) {
        String value = request.getParameter(paramName);

        return "Y".equalsIgnoreCase(value)
                || "on".equalsIgnoreCase(value)
                || "true".equalsIgnoreCase(value)
                || "1".equals(value);
    }

    private static File getUploadDirectory(HttpServletRequest request) {
        String realPath = request.getServletContext().getRealPath(UPLOAD_PATH);

        File uploadDir;

        if (hasText(realPath)) {
            uploadDir = new File(realPath);
        } else {
            uploadDir = new File(
                    System.getProperty("user.home"),
                    "kick-treff-upload/community"
            );
        }

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        return uploadDir;
    }

    private static void validateImage(Part part) {
        String fileName = getSubmittedFileName(part);

        if (!hasText(fileName)) {
            return;
        }

        if (part.getSize() > MAX_IMAGE_SIZE) {
            throw new IllegalArgumentException("이미지는 파일당 최대 5MB까지 업로드할 수 있습니다.");
        }

        String extension = getExtension(fileName);

        if (!isAllowedExtension(extension)) {
            throw new IllegalArgumentException("이미지는 jpg, jpeg, png 형식만 업로드할 수 있습니다.");
        }

        String contentType = part.getContentType();

        if (contentType == null) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }

        if (!"image/jpeg".equalsIgnoreCase(contentType)
                && !"image/png".equalsIgnoreCase(contentType)) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }
    }

    private static boolean isEmptyPart(Part part) {
        if (part == null) {
            return true;
        }

        String fileName = getSubmittedFileName(part);

        return !hasText(fileName) || part.getSize() <= 0;
    }

    private static String getSubmittedFileName(Part part) {
        if (part == null) {
            return "";
        }

        String fileName = part.getSubmittedFileName();

        if (!hasText(fileName)) {
            return "";
        }

        fileName = fileName.replace("\\", "/");

        int index = fileName.lastIndexOf("/");

        if (index >= 0) {
            fileName = fileName.substring(index + 1);
        }

        return fileName;
    }

    private static String getExtension(String fileName) {
        if (!hasText(fileName)) {
            return "";
        }

        int index = fileName.lastIndexOf(".");

        if (index < 0 || index == fileName.length() - 1) {
            return "";
        }

        return fileName.substring(index + 1).toLowerCase();
    }

    private static boolean isAllowedExtension(String extension) {
        return "jpg".equals(extension)
                || "jpeg".equals(extension)
                || "png".equals(extension);
    }

    private static String normalizeFileName(String fileName) {
        if (!hasText(fileName)) {
            return "";
        }

        String safeName = fileName.trim().replace("\\", "/");

        if (safeName.contains("..")) {
            return "";
        }

        if (safeName.startsWith("/")) {
            return "";
        }

        // DB에 community/a.png처럼 저장된 경우도 방어
        if (safeName.contains("/")) {
            safeName = safeName.substring(safeName.lastIndexOf("/") + 1);
        }

        return safeName;
    }

    private static String getArrayValue(String[] array, int index) {
        if (array == null || index < 0 || index >= array.length) {
            return null;
        }

        return array[index];
    }

    private static boolean hasText(String value) {
        return value != null && value.trim().length() > 0;
    }
}