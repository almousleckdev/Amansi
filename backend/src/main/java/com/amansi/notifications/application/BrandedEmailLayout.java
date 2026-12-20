package com.amansi.notifications.application;

import com.amansi.notifications.domain.EmailMessage;
import org.springframework.web.util.HtmlUtils;

import java.util.stream.Collectors;

class BrandedEmailLayout {

    private static final String BRAND_COLOR = "#1b3b36";
    private static final String ACCENT_COLOR = "#e8a317";

    EmailMessage render(String to, EmailContent content) {
        return new EmailMessage(to, content.subject(), text(content), html(content));
    }

    private String text(EmailContent content) {
        var builder = new StringBuilder();
        appendText(builder, content.french());
        builder.append("\n---\n\n");
        appendText(builder, content.english());
        if (content.action() != null) {
            builder.append("\n").append(content.action().label()).append(": ").append(content.action().url()).append("\n");
        }
        builder.append("\nNaddina");
        return builder.toString();
    }

    private void appendText(StringBuilder builder, EmailSection section) {
        builder.append(section.title()).append("\n\n");
        section.paragraphs().forEach(paragraph -> builder.append(paragraph).append("\n\n"));
    }

    private String html(EmailContent content) {
        var action = content.action() == null ? "" : button(content.action());
        return """
            <!doctype html>
            <html><body style="margin:0;background:#f4f6f5;font-family:Arial,Helvetica,sans-serif;color:#1f2a28;">
            <table role="presentation" width="100%%" cellpadding="0" cellspacing="0"><tr><td align="center" style="padding:24px 12px;">
            <table role="presentation" width="560" cellpadding="0" cellspacing="0" style="max-width:560px;background:#ffffff;border-radius:12px;overflow:hidden;">
            <tr><td style="background:%s;padding:20px 28px;color:#ffffff;font-size:20px;font-weight:bold;">Naddina</td></tr>
            <tr><td style="padding:28px;">%s%s<hr style="border:none;border-top:1px solid #e3e8e6;margin:24px 0;">%s%s</td></tr>
            <tr><td style="padding:16px 28px;background:#f4f6f5;color:#6b7774;font-size:12px;">Naddina, Mali</td></tr>
            </table></td></tr></table></body></html>
            """.formatted(BRAND_COLOR, section(content.french()), "", section(content.english()), action);
    }

    private String section(EmailSection section) {
        var paragraphs = section.paragraphs().stream()
            .map(paragraph -> "<p style=\"margin:0 0 12px;font-size:15px;line-height:1.5;\">" + HtmlUtils.htmlEscape(paragraph) + "</p>")
            .collect(Collectors.joining());
        return "<h1 style=\"margin:0 0 14px;font-size:20px;color:" + BRAND_COLOR + ";\">"
            + HtmlUtils.htmlEscape(section.title()) + "</h1>" + paragraphs;
    }

    private String button(EmailAction action) {
        return "<p style=\"margin:24px 0 0;\"><a href=\"" + HtmlUtils.htmlEscape(action.url())
            + "\" style=\"display:inline-block;background:" + ACCENT_COLOR + ";color:#1b3b36;text-decoration:none;"
            + "font-weight:bold;padding:12px 22px;border-radius:8px;\">" + HtmlUtils.htmlEscape(action.label()) + "</a></p>";
    }
}
