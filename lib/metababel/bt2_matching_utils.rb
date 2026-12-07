# frozen_string_literal: true

module HashRefinements
  refine Hash do
    # Special case for hash, default value of
    # ':default_clock_class: {}'.
    def match?(obj)
      self == obj
    end
  end
end

module Babeltrace2Gen
  using HashRefinements

  module BTMatch
    def match?(match_obj)
      attrs_syms = self.class::BT_MATCH_ATTRS
      attrs = attrs_syms.map do |attr_sym|
        match_attr = match_obj.send(attr_sym)
        # In the model, but not in the match, assuming True
        next true if match_attr.nil?

        self_attr = send(attr_sym)

        # Not matching because in the match but not in the model
        next false if self_attr.nil?

        # Continue the recursion
        self_attr.match?(match_attr)
      end.flatten
      return false unless attrs.all?

      attrs.grep(Babeltrace2Gen::GeneratedArg)
    end
  end

  module BTMatchMembers
    def match?(match_obj)
      # Object here have only one symbol, who cannot be nil
      attr_sym = self.class::BT_MATCH_ATTRS[0]

      self_members = send(attr_sym)
      match_members = match_obj.send(attr_sym)

      # For each match member, find the one model member it matches (if any)
      matched = match_members.filter_map do |match_member|
        matches = self_members.filter { |member| member.match?(match_member) }
        # Check that one match_member only match zero or one member.
        unless matches.length < 2
          raise "Match expression '#{match_member.name}' must match only one member, '#{matches.length}' matched #{matches.map(&:name)}."
        end

        [match_member, matches.first] unless matches.empty?
      end

      # We didn't match anything, or not all match members found a match
      return false if matched.empty? || matched.length != match_members.length

      warn_aliased_members(matched)
      matched.map { |_, member| member.bt_get_variable }
    end

    private

    # Several match members matching the same model member is valid: the callback
    # receives that member's value once per match member. Warn, as it may be unintended.
    def warn_aliased_members(matched)
      matched.group_by { |_, member| member }.each do |member, pairs|
        next if pairs.length < 2

        *init, last = pairs.map { |match_member, _| "'#{match_member.name}'" }
        warn "Warning: in #{match_location}, the #{pairs.length} match members #{init.join(', ')} and #{last} match " \
             "the same member '#{member.name}': these #{pairs.length} callback arguments are aliases of the same value."
      end
    end

    # Where the members are (event, stream or trace environment), for messages
    def match_location
      node = self
      node = node.parent until node.nil? || node.is_a?(BTEventClass) || node.is_a?(BTStreamClass)
      case node
      when BTEventClass then "event '#{node.name}'"
      when BTStreamClass then "stream '#{node.name}'"
      else 'the trace environment'
      end
    end
  end
end
