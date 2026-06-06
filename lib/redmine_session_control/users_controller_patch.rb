# frozen_string_literal: true

module RedmineSessionControl
  module UsersControllerPatch
    def self.apply!
      return if @applied

      @applied = true

      UsersController.prepend_view_path File.expand_path('../../app/views', __dir__)

      # Use a heredoc so index is defined in UsersController lexical scope (Paginator resolves correctly).
      UsersController.class_eval USERS_INDEX_PATCH, __FILE__, __LINE__
    end

    USERS_INDEX_PATCH = <<~RUBY
      unless method_defined?(:index_without_session_control)
        alias_method :index_without_session_control, :index

        def index
          sort_init 'login', 'asc'
          sort_update %w(login firstname lastname admin created_on last_login_on)

          case params[:format]
          when 'xml', 'json'
            @offset, @limit = api_offset_and_limit
          else
            @limit = per_page_option
          end

          @status = params[:status] || 1

          scope = User.logged.status(@status).preload(:email_address)
          scope = scope.like(params[:name]) if params[:name].present?
          scope = scope.in_group(params[:group_id]) if params[:group_id].present?

          if params[:twofa].present?
            case params[:twofa].to_i
            when 1
              scope = scope.where.not(twofa_scheme: nil)
            when 0
              scope = scope.where(twofa_scheme: nil)
            end
          end

          if params[:multi_session].present?
            case params[:multi_session].to_i
            when 1
              scope = scope.where(allow_multi_session: true)
            when 0
              scope = scope.where(allow_multi_session: false)
            end
          end

          @user_count = scope.count
          @user_pages = Redmine::Pagination::Paginator.new @user_count, @limit, params['page']
          @offset ||= @user_pages.offset
          @users = scope.order(sort_clause).limit(@limit).offset(@offset).to_a

          respond_to do |format|
            format.html do
              @groups = Group.givable.sort
              render :layout => !request.xhr?
            end
            format.csv do
              send_data(users_to_csv(scope.order(sort_clause)), :type => 'text/csv; header=present', :filename => 'users.csv')
            end
            format.api
          end
        end
      end
    RUBY
  end
end
