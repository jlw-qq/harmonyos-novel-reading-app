package com.cafuc.novelapp;


import com.baomidou.mybatisplus.generator.FastAutoGenerator;
import com.baomidou.mybatisplus.generator.engine.FreemarkerTemplateEngine;


public class CodeGenerator {
    public static void main(String[] args) {
        FastAutoGenerator.create("jdbc:mysql://127.0.0.1:3306/novel_reader?serverTimezone=Asia/Shanghai&useUnicode=true&characterEncoding=utf-8&zeroDateTimeBehavior=convertToNull&useSSL=false&allowPublicKeyRetrieval=true",
                        "root", "123456")
                .globalConfig(builder -> builder
                        .author("Baomidou")
                        .outputDir("D:\\JavaProject\\novelApp\\harmonyos-novel-reading-app_1\\backend\\novelApp\\src\\main\\java")
                )
                .packageConfig(builder -> builder
                        .parent("com.cafuc.novelapp")
                        .entity("bean")
                        .mapper("mapper")
                        .service("service")
                        .serviceImpl("service.Impl")
                        .xml("mapper.xml")
                )
                .strategyConfig(builder -> {
                    builder.addInclude("chapter") // 设置需要生成的表名
                            .entityBuilder()
                            .enableLombok() // 启用 Lombok
                            .enableTableFieldAnnotation() // 启用字段注解
                            .controllerBuilder()
                            .enableRestStyle(); // 启用 REST 风格
                })
                .templateEngine(new FreemarkerTemplateEngine())
                .execute();
    }
}