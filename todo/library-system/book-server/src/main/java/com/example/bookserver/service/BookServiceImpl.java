package com.example.bookserver.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.example.bookserver.entity.Book;
import com.example.bookserver.mapper.BookMapper;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class BookServiceImpl extends ServiceImpl<BookMapper, Book> implements BookService {

    @Override
    public List<Book> searchByTitle(String title) {
        QueryWrapper<Book> queryWrapper = new QueryWrapper<>();
        if (title != null && !title.trim().isEmpty()) {
            queryWrapper.like("title", title);
        }
        queryWrapper.orderByDesc("create_time");
        return this.list(queryWrapper);
    }
}
