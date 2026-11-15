-- Posts already reference categories; add the shopping option for new posts.
insert into public.categories (name, description, icon_name)
values ('Shopping & Malls', 'Shopping malls, shops and local shopping spots.', 'shopping_bag')
on conflict (name) do nothing;
