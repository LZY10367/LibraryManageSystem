package com.example.bookserver.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.bookserver.entity.Book;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface BookMapper extends BaseMapper<Book> {
    // BaseMapper已经提供了基本的CRUD方法，无需额外编写
}
