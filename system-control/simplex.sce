// 初期のタブローを設定
//T = [-1 -2 0 0 0; 1 3 1 0 9; 2 1 0 1 8]
T=[-2 -1 0 0 0 0 0 0; 1 5 1 0 0 0 0 50; 3 4 0 1 0 0 0 60; 2 3 0 0 1 0 0 34; 1 1 0 0 0 1 0 14; 5 1 0 0 0 0 1 50]
sizeT = size(T);
N=0
while min( T(1,1:sizeT(2)-1) ) < 0 do
if N>10 then break end
// まず j* を求める．
top_row=T(1,:);

[asc_top_row_value,asc_top_row_index]=gsort(top_row,'g','i');
jstar_value = asc_top_row_value(1); // ループの条件から、必ず負の数になる
jstar_index = asc_top_row_index(1);
if asc_top_row_value(2) < 0 then
    jstar_value = asc_top_row_value(2);
    jstar_index = asc_top_row_index(2);
end

// 次に i* を求める．
b_column = T(2:sizeT(1),sizeT(2));
jstar_column = T(2:sizeT(1),jstar_index);
quotient_b_column = b_column;
for k=1:sizeT(1)-1 do
    quotient_b_column(k) = quotient_b_column(k) / jstar_column(k);
end
istar_value=0;
istar_index=0;
[asc_quotient_b_column_value,asc_quotient_b_column_index]=gsort(quotient_b_column,'g','i');
for k=1:size(quotient_b_column,1) do
    if asc_quotient_b_column_value(k) > 0 then
        istar_value=asc_quotient_b_column_value(k);
        istar_index=asc_quotient_b_column_index(k);
        break
    end
end
istar_index=istar_index+1; // b_columnはTの先頭行を含まないため
// 最後にタブローを更新する
T_istarjstar = T(istar_index,jstar_index);
for k=1:sizeT(2) do
    T(istar_index,k) = T(istar_index,k)/T_istarjstar; // i*行の各要素をT_i*j*で割る
end
prev_T=T;
for i=1:sizeT(1) do
    if i==istar_index then
        // 何もしない
    else
        for j=1:sizeT(2) do
            T(i,j)=prev_T(i,j)-prev_T(istar_index,j)*prev_T(i,jstar_index);
        end
    end
end
T // 更新したタブローを表示
N=N+1;
end
